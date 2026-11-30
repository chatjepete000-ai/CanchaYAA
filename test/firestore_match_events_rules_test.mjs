// Eventos del partido (goles, tarjetas, cambios).
// Run only against the demo emulator.
//
// firebase emulators:exec --only firestore --project demo-canchaya \
//   --config firebase.emulators.json "node test/firestore_match_events_rules_test.mjs"
import assert from 'node:assert/strict';
const host = process.env.FIRESTORE_EMULATOR_HOST;
if (!host || !/^(127\.0\.0\.1|localhost):\d+$/.test(host)) throw Error('Local emulator required');
const project = 'demo-canchaya';
const root = `http://${host}/v1/projects/${project}/databases/(default)/documents`;
const path = p => `projects/${project}/databases/(default)/documents/${p}`;
const token = uid => {
  const enc = o => Buffer.from(JSON.stringify(o)).toString('base64url');
  return `${enc({alg:'none',typ:'JWT'})}.${enc({sub:uid,user_id:uid,email:`${uid}@test.com`,email_verified:true,aud:project,iss:`https://securetoken.google.com/${project}`,iat:Math.floor(Date.now()/1000),exp:Math.floor(Date.now()/1000)+3600,firebase:{sign_in_provider:'password'}})}.`;
};
const value = v => v === null ? {nullValue:null} : v instanceof Date ? {timestampValue:v.toISOString()} :
  typeof v === 'string' ? {stringValue:v} : typeof v === 'boolean' ? {booleanValue:v} :
  typeof v === 'number' ? (Number.isInteger(v) ? {integerValue:String(v)} : {doubleValue:v}) :
  Array.isArray(v) ? {arrayValue:{values:v.map(value)}} : {mapValue:{fields:fields(v)}};
const fields = o => Object.fromEntries(Object.entries(o).map(([k,v]) => [k,value(v)]));
async function request(suffix, uid, body, method='POST') {
  return fetch(root+suffix,{method, headers:{'Content-Type':'application/json', ...(uid ? {Authorization:`Bearer ${uid === 'owner' ? 'owner' : token(uid)}`} : {})}, body:body ? JSON.stringify(body) : undefined});
}
const write = (p,data,mask,stamps=[],extraTransforms=[]) => ({update:{name:path(p),fields:fields(data)},
  ...(mask ? {updateMask:{fieldPaths:mask}} : {}),
  ...((stamps.length || extraTransforms.length) ? {updateTransforms:[
    ...stamps.map(fieldPath => ({fieldPath,setToServerValue:'REQUEST_TIME'})),
    ...extraTransforms,
  ]} : {})});
const commit = (uid,writes) => request(':commit',uid,{writes});
async function check(response, allowed, label) {
  const text = await response.text();
  assert.equal(response.ok,allowed,`${label}: ${response.status} ${text}`);
  if (!allowed) assert.match(text,/PERMISSION_DENIED/,label);
  console.log(`PASS ${label}`);
}

await fetch(`http://${host}/emulator/v1/projects/${project}/databases/(default)/documents`,{method:'DELETE'});
const game = (status) => ({leagueId:'l',tournamentId:'t',homeTeamId:'a',awayTeamId:'b',homeTeamName:'A',awayTeamName:'B',status});
await check(await commit('owner',[
  write('leagues/l',{adminUserIds:['admin']}),
  write('leagues/l2',{adminUserIds:['otherAdmin']}),
  write('tournamentMatches/m',game('completed')),
  write('tournamentMatches/x',game('cancelled')),
]),true,'seed fixture');

const event = (over={}) => ({tournamentId:'t',leagueId:'l',matchId:'m',teamId:'a',type:'goal',minute:23,
  playerName:'Juan Pérez',playerUserId:'',playerInName:'',createdByUserId:'admin',...over});
const add = (uid, data, id='e1') => commit(uid,[write(`matchEvents/${id}`,data,null,['createdAt'])]);

await check(await add('player',event({createdByUserId:'player'})),false,'player cannot add events');
await check(await add('otherAdmin',event({createdByUserId:'otherAdmin'})),false,'admin of another league cannot add events');
await check(await add('admin',event({teamId:'c'})),false,'team must play the match');
await check(await add('admin',event({type:'corner'})),false,'unknown event type rejected');
await check(await add('admin',event({minute:131})),false,'minute up to 130');
await check(await add('admin',event({minute:'23'})),false,'minute must be a number');
await check(await add('admin',event({playerName:''})),false,'player name required');
await check(await add('admin',event({tournamentId:'otro'})),false,'tournament must match the match');
await check(await add('admin',event({type:'sub'})),false,'a substitution needs who comes in');
await check(await add('admin',event({playerInName:'Luis'})),false,'only substitutions have who comes in');
await check(await add('admin',event({matchId:'x'})),false,'no events on a cancelled match');
await check(await add('admin',event({createdByUserId:'otro'})),false,'cannot spoof the author');
await check(await add('admin',{...event(),extra:1}),false,'unknown fields rejected');
await check(await add('admin',event()),true,'admin adds a goal');
await check(await add('admin',event({type:'yellow',minute:40,teamId:'b',playerName:'Pedro'}),'e2'),true,'admin adds a yellow card');
await check(await add('admin',event({type:'sub',minute:60,playerName:'Juan Pérez',playerInName:'Luis'}),'e3'),true,'admin adds a substitution');
await check(await request('/matchEvents/e1','player',null,'GET'),true,'any signed-in user reads events');
await check(await commit('admin',[write('matchEvents/e1',{minute:24},['minute'])]),false,'events are not edited');
await check(await commit('player',[{delete:path('matchEvents/e1')}]),false,'player cannot delete events');
await check(await commit('admin',[{delete:path('matchEvents/e1')}]),true,'admin deletes a wrong event');
console.log('ALL MATCH EVENT RULE TESTS PASSED');
