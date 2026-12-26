import assert from 'node:assert/strict';
const auth = 'http://127.0.0.1:19099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo';
const db = 'http://127.0.0.1:18087/v1/projects/demo-airvault/databases/(default)/documents/users/';
for (const role of ['customer','admin','warehouse_staff','disabled']) {
  const email = role+'@example.test';
  const signup = await fetch(auth,{method:'POST',headers:{'Content-Type':'application/json'},
    body:JSON.stringify({email,password:'demo-only-123',returnSecureToken:true})});
  assert.equal(signup.status,200);
  const {localId} = await signup.json();
  const str = stringValue => ({stringValue});
  const result = await fetch(db+localId,{method:'PATCH',headers:{
    Authorization:'Bearer owner','Content-Type':'application/json'},
    body:JSON.stringify({fields:{name:str('Test'),email:str(email),role:str(role==='disabled'?'customer':role),
      status:str(role==='disabled'?'disabled':'active'),registeredAt:{timestampValue:new Date().toISOString()}}})});
  assert.equal(result.status,200);
  console.log('Seeded',role);
}
