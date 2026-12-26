import assert from 'node:assert/strict';

const auth = process.env.FIREBASE_AUTH_EMULATOR_HOST;
const db = process.env.FIRESTORE_EMULATOR_HOST;
assert.match(auth ?? '', /^127\.0\.0\.1:\d+$/);
assert.match(db ?? '', /^127\.0\.0\.1:\d+$/);
const root = 'projects/demo-airvault/databases/(default)/documents';
const email = 'customer@example.test';
const signup = await fetch('http://' + auth + '/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo', {
  method:'POST', headers:{'Content-Type':'application/json'},
  body:JSON.stringify({ email, password:'test-account', returnSecureToken:true })
});
assert.equal(signup.status,200);
const {idToken,localId} = await signup.json();
const headers = {'Content-Type':'application/json', Authorization:'Bearer '+idToken};
const url = 'http://'+db+'/v1/'+root;
const str = stringValue => ({stringValue});
async function write(role, status='active', uid=localId, extra={}) {
  const fields = {name:str('Customer'),email:str(email),role:str(role),status:str(status),...extra};
  const response = await fetch(url+':commit',{method:'POST',headers,body:JSON.stringify({writes:[{
    update:{name:root+'/users/'+uid,fields},
    updateTransforms:[{fieldPath:'registeredAt',setToServerValue:'REQUEST_TIME'}]
  }]})});
  return response.status;
}
assert.equal(await write('admin'),403);
assert.equal(await write('warehouse_staff'),403);
assert.equal(await write('customer','disabled'),403);
assert.equal(await write('customer','active','other'),403);
assert.equal(await write('customer','active',localId,{email:str('other@example.test')}),403);
assert.equal(await write('customer','active',localId,{admin:{booleanValue:true}}),403);
assert.equal(await write('customer'),200);
assert.equal(await write('admin'),403);
assert.equal(await write('warehouse_staff'),403);
const profile = url+'/users/'+localId;
const second = await fetch('http://' + auth + '/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo', {
  method: 'POST', headers: {'Content-Type':'application/json'},
  body: JSON.stringify({email:'second@example.test', password:'other-test-account', returnSecureToken:true})
});
assert.equal(second.status, 200);
const other = {Authorization:'Bearer '+(await second.json()).idToken};
assert.equal((await fetch(profile,{headers:other})).status,403);
assert.equal((await fetch(url+'/users',{headers})).status,403);
assert.equal((await fetch(profile,{headers:other,method:'DELETE'})).status,403);
for (const requester of [headers, other]) {
  const change = await fetch(profile+'?updateMask.fieldPaths=role',{
    method:'PATCH',headers:{...requester,'Content-Type':'application/json'},
    body:JSON.stringify({fields:{role:str('admin')}})
  });
  assert.equal(change.status,403);
}
assert.equal((await fetch(profile)).status,403);
const data = await (await fetch(profile,{headers})).json();
assert.equal(data.fields.role.stringValue,'customer');
assert.ok(data.fields.registeredAt.timestampValue);
assert.equal((await fetch(profile,{headers,method:'DELETE'})).status,403);
console.log('Customer-only Firestore rules passed.');
