// Crear ligas y criterios de desempate.
// Run only against the demo emulator.
//
// firebase emulators:exec --only firestore --project demo-canchaya \
//   --config firebase.emulators.json "node test/firestore_leagues_tiebreakers_rules_test.mjs"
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
const tournament = {leagueId:'l',name:'Apertura',category:'Libre',city:'Montemorelos',season:'2026',
  format:'football7',status:'active',createdByUserId:'admin',createdAt:new Date(),updatedAt:new Date()};
const publicData = (extra={}) => ({leagueId:'l',name:'Apertura',category:'Libre',city:'Montemorelos',season:'2026',
  format:'football7',status:'active',...extra});
await check(await commit('owner',[
  write('users/root',{role:'admin',adminScope:'platform',status:'active'}),
  write('users/suspended',{role:'admin',adminScope:'platform',status:'suspended'}),
  write('users/leagueAdmin',{role:'admin',adminScope:'league',status:'active'}),
  write('leagues/l',{adminUserIds:['admin']}),
  write('tournaments/t',tournament),
  write('publicTournaments/t',{...publicData(),updatedAt:new Date()}),
]),true,'seed fixture');

// Crear ligas.
const league = (uid, extra={}) => ({name:'Liga Norte',organizationName:'',city:'Linares',description:'',
  status:'active',adminUserIds:[uid],createdByUserId:uid,...extra});
const create = (uid, data, id='nueva') => commit(uid,[write(`leagues/${id}`,data,null,['createdAt','updatedAt'])]);
await check(await create('leagueAdmin',league('leagueAdmin')),false,'league admin cannot create leagues');
await check(await create('suspended',league('suspended')),false,'suspended platform admin cannot create leagues');
await check(await create('player',league('player')),false,'player cannot create leagues');
await check(await create('root',league('root',{adminUserIds:['root','otro']})),false,'only self as first admin');
await check(await create('root',league('root',{name:'L'})),false,'name too short');
await check(await create('root',{...league('root'),extra:1}),false,'unknown fields rejected');
await check(await create('root',league('root')),true,'platform admin creates a league');
await check(await commit('root',[write('leagues/nueva',{name:'Otro'},['name'])]),false,'leagues are edited in the console');

// Desempates.
const set = (uid, list, publicList=list) => commit(uid,[
  write('tournaments/t',{tiebreakers:list},['tiebreakers','updatedAt'],['updatedAt']),
  write('publicTournaments/t',publicData({tiebreakers:publicList}),null,['updatedAt']),
]);
await check(await set('player',['head_to_head']),false,'player cannot change tiebreakers');
await check(await set('admin',[]),false,'at least one criterion');
await check(await set('admin',['goals_for','goals_for']),false,'no repeated criteria');
await check(await set('admin',['fair_play']),false,'unknown criterion rejected');
await check(await set('admin',['goal_difference','goals_for','head_to_head','wins','goal_difference']),false,'at most four');
await check(await set('admin',['head_to_head','goal_difference'],['goal_difference']),false,'public copy must match');
await check(await set('admin',['head_to_head','goal_difference','goals_for']),true,'admin saves tiebreakers and public copy');
await check(await commit('admin',[write('publicTournaments/t',publicData(),null,['updatedAt'])]),false,'public copy cannot drop the tiebreakers');
console.log('ALL LEAGUE AND TIEBREAKER RULE TESTS PASSED');
