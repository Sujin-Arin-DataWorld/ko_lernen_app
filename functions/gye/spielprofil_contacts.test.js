"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const {createHash} = require("node:crypto");
const {CALLABLE_OPTIONS, createSpielprofilContacts, phoneDigest} = require("./spielprofil_contacts");

function harness(secret = "local-test-only-contact-discovery-secret-0000") {
  const values = new Map(), users = new Map();
  let time = Date.UTC(2026, 11, 1);
  function ref(path) {
    const parts = path.split("/");
    const owner = parts[0] === "users" ? {id:parts[1],parent:{path:"users"}} : null;
    return {path,id:parts.at(-1),parent:{parent:owner},delete:async () => values.delete(path)};
  }
  function snap(r) {
    const v = values.get(r.path);
    return {exists:values.has(r.path),id:r.id,ref:r,data:() => v,get:(key) => v?.[key]};
  }
  const getAll = async (...refs) => refs.map(snap);
  const db = {
    doc:ref, getAll, runTransaction:(fn) => fn({getAll,get:async (r) => snap(r),
      set:(r,v) => values.set(r.path,v)}),
    collectionGroup:() => ({where:(_f,_op,keys) => ({get:async () => ({
      docs:[...values.entries()].filter(([p,v]) => p.endsWith("/visibility") && keys.includes(v.lookupKey))
        .map(([p]) => snap(ref(p))),
    })})}),
  };
  const auth = {getUser:async (uid) => users.get(uid), getUsers:async (ids) =>
    ({users:ids.map((i) => users.get(i.uid)).filter(Boolean)})};
  const run = createSpielprofilContacts({db,auth,now:() => time,getSecret:() => secret,
    fail:(code) => Object.assign(new Error(code),{code})});
  function add(uid,number) {
    users.set(uid,{uid,phoneNumber:number,providerData:[{providerId:"phone",uid:number}]});
  }
  add("a","+4915111111111"); add("b","+4915222222222");
  function request(uid,data) {
    return {app:{appId:"app"},auth:{uid,token:{phone_number:users.get(uid).phoneNumber,
      firebase:{sign_in_provider:"google.com"}}},data:{owner:uid,...data}};
  }
  const call = (uid,data) => run(request(uid,data));
  const opt = (uid) => call(uid,{operation:"visibility",enabled:true,ageEligible:true});
  const match = (uid, numbers) => call(uid,{operation:"match",ageEligible:true,hashes:numbers.map(phoneDigest)});
  return {values,users,add,request,run,call,opt,match,tomorrow:() => {time += 86400001;}};
}

test("only current verified, independently discoverable accounts are returned by input position", async () => {
  const h = harness();
  const phones = ["+4915111111111","+4915222222222","+4915333333333"];
  await h.opt("a");
  assert.deepEqual(await h.match("a",phones),{matches:[]});
  await h.opt("b");
  assert.deepEqual(await h.match("a",phones),{matches:[1]});
  assert.deepEqual(await h.call("b",{operation:"status"}),{enabled:true});
  const stored = JSON.stringify([...h.values.values()]);
  assert.ok(phones.every((phone) => !stored.includes(phone) && !stored.includes(phoneDigest(phone))));
  assert.ok([...h.values.keys()].every((path) => /^users\/[ab]\/spielprofil_discovery\/(visibility|quota)$/.test(path)));
  await h.call("b",{operation:"visibility",enabled:false,ageEligible:false});
  assert.deepEqual(await h.match("a",phones),{matches:[]});
});

test("phone reassignment, missing phone provider, disabled and deleting peers become invisible", async () => {
  const h = harness(); const old = h.users.get("b").phoneNumber;
  await h.opt("b"); h.add("b","+4915888888888");
  assert.deepEqual(await h.match("a",[old,h.users.get("b").phoneNumber]),{matches:[]});
  h.add("b",old); h.users.get("b").disabled=true;
  assert.deepEqual(await h.match("a",[old]),{matches:[]});
  h.users.get("b").disabled=false; h.users.get("b").providerData=[];
  assert.deepEqual(await h.match("a",[old]),{matches:[]});
  h.add("b",old);h.values.set("account_deletions/b",{});
  assert.deepEqual(await h.match("a",[old]),{matches:[]});
  h.values.set("account_deletions/a",{});
  await assert.rejects(h.match("a",[old]),{code:"failed-precondition"});
});

test("auth, replay-protected App Check, UID, phone and age are required", async () => {
  await assert.rejects(harness("").opt("a"), {code:"unavailable"});
  assert.equal(CALLABLE_OPTIONS.enforceAppCheck,true);
  assert.equal(CALLABLE_OPTIONS.consumeAppCheckToken,true);
  const h=harness();const data={operation:"match",ageEligible:true,hashes:[phoneDigest("+4915222222222")]};
  for (const [mutate,code] of [
    [(r) => delete r.app,"failed-precondition"],[(r) => {r.app.alreadyConsumed=true;},"failed-precondition"],
    [(r) => delete r.auth,"unauthenticated"],[(r) => {r.data.owner="b";},"permission-denied"],
    [(r) => {r.auth.token.firebase.sign_in_provider="anonymous";},"unauthenticated"],
    [(r) => {r.auth.token.phone_number="+491234567890";},"failed-precondition"],
    [(r) => {r.data.ageEligible=false;},"failed-precondition"],
    [(r) => {r.data.hashes=["+4915222222222"];},"invalid-argument"],
    [(r) => {r.data.hashes=[...r.data.hashes,...r.data.hashes];},"invalid-argument"],
    [(r) => {r.data.extraNames=["name"];},"invalid-argument"],
  ]) {
    const r=h.request("a",{...data});mutate(r);await assert.rejects(h.run(r),{code});
  }
  assert.equal(h.values.size,0);
});

test("quota caps hashes across calls; opting out never needs quota or eligibility", async () => {
  const h=harness();
  const hashes=Array.from({length:300},(_,i) => createHash("sha256").update(String(i)).digest("hex"));
  for(let i=0;i<4;i++) await h.call("a",{operation:"match",hashes,ageEligible:true});
  const data={operation:"match",hashes,ageEligible:true};
  await assert.rejects(h.call("a",data),{code:"resource-exhausted"});
  assert.deepEqual(await h.call("a",{operation:"visibility",enabled:false,ageEligible:false}),{enabled:false});
  h.tomorrow();assert.deepEqual(await h.call("a",data),{matches:[]});
  await assert.rejects(h.call("a",{...data,hashes:[...hashes,phoneDigest("+4915111111111")]}),
    {code:"invalid-argument"});
});
