// Eliminar cuenta y salir del equipo.
// Run only against the demo emulator.
//
// firebase emulators:exec --only firestore --project demo-canchaya \
//   --config firebase.emulators.json "node test/firestore_account_rules_test.mjs"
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

const assignment = (uid, role, status='active') => ({userId:uid,userEmail:`${uid}@test.com`,userDisplayName:uid,
  teamId:'a',leagueId:'l',tournamentId:'t',role,status,assignedByUserId:'admin'});
await check(await commit('owner',[
  write('leagues/l',{adminUserIds:['admin']}),
  write('teams/a',{name:'A',leagueId:'l',tournamentId:'t',status:'active',managerUserIds:['manager'],playerUserIds:['p1','p2']}),
  write('teamAssignments/as_p1',assignment('p1','player')),
  write('teamAssignments/as_p2',assignment('p2','player')),
  write('teamAssignments/as_m',assignment('manager','teamManager')),
  write('users/p1',{displayName:'Uno',role:'player',adminScope:'none',status:'active'}),
  write('users/p2',{displayName:'Dos',role:'player',adminScope:'none',status:'active'}),
  write('notifications/n1',{recipientUserId:'p1',title:'x',body:'y',type:'match_created'}),
  write('notifications/n2',{recipientUserId:'p2',title:'x',body:'y',type:'match_created'}),
]),true,'seed fixture');

const finish = (id) => write(`teamAssignments/${id}`,{status:'finished'},['status','finishedAt','updatedAt'],['finishedAt','updatedAt']);
const team = (players, managers) => write('teams/a',{playerUserIds:players,managerUserIds:managers},['playerUserIds','managerUserIds','updatedAt'],['updatedAt']);

await check(await commit('p1',[finish('as_p1')]),false,'cannot finish assignment while still on the team');
await check(await commit('p1',[finish('as_p2'),team(['p1'],['manager'])]),false,'cannot remove another player');
await check(await commit('p1',[finish('as_p1'),team([],['manager'])]),false,'cannot remove others while leaving');
await check(await commit('p1',[finish('as_p1'),team(['p2'],[])]),false,'cannot remove the manager while leaving');
await check(await commit('p1',[finish('as_p1'),team(['p2','intruso'],['manager'])]),false,'cannot add people while leaving');
await check(await commit('p1',[finish('as_p1'),team(['p2'],['manager'])]),true,'player leaves the team');
await check(await commit('manager',[finish('as_m'),team(['p2'],[])]),true,'manager leaves the team');
await check(await commit('p2',[write('teamAssignments/as_p2',{status:'active',role:'teamManager'},['status','role','updatedAt'],['updatedAt'])]),false,'cannot promote own assignment');

await check(await commit('p2',[{delete:path('notifications/n1')}]),false,'cannot delete someone else notice');
await check(await commit('p1',[{delete:path('notifications/n1')}]),true,'recipient deletes own notice');
await check(await commit('p2',[{delete:path('users/p1')}]),false,'cannot delete another profile');
await check(await commit('p1',[{delete:path('users/p1')}]),true,'user deletes own profile');

console.log('ALL ACCOUNT RULE TESTS PASSED');
