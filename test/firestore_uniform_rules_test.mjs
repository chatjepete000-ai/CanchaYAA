// Uniforme del equipo.
// Run only against the demo emulator.
//
// firebase emulators:exec --only firestore --project demo-canchaya \
//   --config firebase.emulators.json "node test/firestore_uniform_rules_test.mjs"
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
await check(await commit('owner',[
  write('leagues/l',{adminUserIds:['admin']}),
  write('teams/a',{name:'A',leagueId:'l',tournamentId:'t',status:'active',managerUserIds:['manager'],playerUserIds:['p1']}),
]),true,'seed fixture');

const uniform = (uid, data) => commit(uid,[write('teams/a',data,[...Object.keys(data),'updatedAt'],['updatedAt'])]);
await check(await uniform('manager',{uniformDescription:'Rojo con franja negra',uniformPrimaryColor:'#C62828',uniformSecondaryColor:'#111111'}),true,'manager saves the uniform');
await check(await uniform('admin',{uniformPrimaryColor:'#1565C0',uniformSecondaryColor:''}),true,'league admin saves the uniform');
await check(await uniform('p1',{uniformPrimaryColor:'#FFFFFF'}),false,'player cannot change the uniform');
await check(await uniform('manager',{uniformPrimaryColor:'red'}),false,'color must be #RRGGBB');
await check(await uniform('manager',{uniformSecondaryColor:'#c62828'}),false,'color must be uppercase hex');
await check(await uniform('manager',{uniformDescription:'x'.repeat(81)}),false,'description up to 80 characters');
await check(await uniform('manager',{uniformPrimaryColor:'#C62828',playerUserIds:[]}),false,'cannot touch the roster with the uniform');
console.log('ALL UNIFORM RULE TESTS PASSED');
