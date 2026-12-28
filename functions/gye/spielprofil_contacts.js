"use strict";

const {createHash, createHmac} = require("node:crypto");
const {activeDeletionOperation} = require("./tester_feedback_runtime");

const CALLABLE_OPTIONS = Object.freeze({
  region: "europe-west3", enforceAppCheck: true, consumeAppCheckToken: true,
  timeoutSeconds: 60, maxInstances: 12,
});
const DOMAIN = "hangul-sori/spielprofil/phone/v1:";
const MAX_BATCH = 300;
const DAY = 24 * 60 * 60 * 1000;

function phoneDigest(phone) {
  return createHash("sha256").update(DOMAIN + phone).digest("hex");
}

function verifiedPhone(user) {
  const number = user?.phoneNumber;
  return !user?.disabled && typeof number === "string" && /^\+[1-9]\d{6,14}$/.test(number) &&
    user.providerData?.some((p) => p.providerId === "phone" && p.uid === number)
    ? number : null;
}

// Eligibility is the existing local age gate's self-attestation. The user's
// birth year is never sent. Only separate opt-in creates a discoverable record.
function createSpielprofilContacts({db, auth, getSecret, fail, now = Date.now}) {
  const ref = (uid, name) => db.doc(`users/${uid}/spielprofil_discovery/${name}`);
  const marker = (uid) => db.doc(`account_deletions/${uid}`);
  return async function contacts(request) {
    const uid = request.auth?.uid;
    const d = request.data;
    if (!request.app?.appId || request.app.alreadyConsumed) throw fail("failed-precondition");
    if (typeof uid !== "string" || !uid || uid.includes("/") ||
        typeof request.auth.token?.firebase?.sign_in_provider !== "string" ||
        request.auth.token?.firebase?.sign_in_provider === "anonymous") throw fail("unauthenticated");
    if (!d || d.owner !== uid) throw fail("permission-denied");
    const keys = {status: ["owner","operation"], visibility: ["owner","operation","enabled","ageEligible"],
      match: ["owner","operation","hashes","ageEligible"]};
    if (!Object.hasOwn(keys, d.operation) || Object.keys(d).some((k) => !keys[d.operation].includes(k)))
      throw fail("invalid-argument");
    if (d.operation === "visibility" && typeof d.enabled !== "boolean") throw fail("invalid-argument");
    const hide = d.operation === "visibility" && !d.enabled;
    const match = d.operation === "match";
    if ((match || (d.operation === "visibility" && !hide)) && d.ageEligible !== true)
      throw fail("failed-precondition");
    if (match && (!Array.isArray(d.hashes) || d.hashes.length < 1 || d.hashes.length > MAX_BATCH ||
        d.hashes.some((h) => typeof h !== "string" || !/^[0-9a-f]{64}$/.test(h)) ||
        new Set(d.hashes).size !== d.hashes.length)) throw fail("invalid-argument");

    const visibility = ref(uid, "visibility");
    if (hide) {
      // Removing an opt-in is possible after a phone change or age correction.
      await visibility.delete();
      return {enabled: false};
    }
    const user = await auth.getUser(uid);
    const phone = verifiedPhone(user);
    if (!phone || phone !== request.auth.token.phone_number) {
      if (d.operation === "status") return {enabled: false};
      throw fail("failed-precondition");
    }
    const secret = getSecret();
    if (typeof secret !== "string" || Buffer.byteLength(secret) < 32) throw fail("unavailable");
    const keyFor = (digest) => createHmac("sha256", secret).update(digest).digest("hex");
    const binding = keyFor(phoneDigest(phone));
    if (d.operation === "status") {
      const [state, deletion] = await db.getAll(visibility, marker(uid));
      return {enabled: !deletion.exists && state.get("lookupKey") === binding && state.get("eligible") === true};
    }
    const quota = ref(uid, "quota");
    await db.runTransaction(async (tx) => {
      const [deletion, ledger] = await tx.getAll(marker(uid), quota);
      if (deletion.exists || await activeDeletionOperation({firestore:db, transaction:tx, uid})) {
        throw fail("failed-precondition");
      }
      const ts = now();
      const last = ledger.data() || {};
      const current = Number.isFinite(last.start) && ts - last.start < DAY;
      const start = current ? last.start : ts;
      const cost = match ? d.hashes.length : 0;
      const used = (current ? last.used : 0) + cost;
      const calls = (current ? last.calls : 0) + 1;
      if (used > 1200 || calls > 30) throw fail("resource-exhausted");
      tx.set(quota, {start, used, calls});
      if (!match) tx.set(visibility, {lookupKey: binding, eligible: true});
    });
    if (!match) return {enabled: true};

    const positions = new Map(d.hashes.map((h, i) => [keyFor(h), i]));
    const allKeys = [...positions.keys()];
    const candidates = [];
    // Firestore supports up to 30 disjunctions; reads are exclusive to the
    // server. Its account-deletion worker already removes all user descendants.
    for (let i = 0; i < allKeys.length; i += 30) {
      const snapshot = await db.collectionGroup("spielprofil_discovery")
        .where("lookupKey", "in", allKeys.slice(i, i + 30)).get();
      for (const doc of snapshot.docs) {
        const owner = doc.ref.parent.parent;
        if (doc.id === "visibility" && owner?.parent.path === "users" && owner.id !== uid &&
            doc.get("eligible") === true) candidates.push({uid:owner.id, ref:doc.ref, key:doc.get("lookupKey")});
      }
    }
    const confirmed = [];
    for (let i = 0; i < candidates.length; i += 100) {
      const chunk = candidates.slice(i, i + 100);
      const {users} = await auth.getUsers(chunk.map((c) => ({uid:c.uid})));
      const phones = new Map(users.map((u) => [u.uid, verifiedPhone(u)]));
      for (const c of chunk) {
        const num = phones.get(c.uid);
        if (num && keyFor(phoneDigest(num)) === c.key) confirmed.push(c);
      }
    }
    const matches = await db.runTransaction(async (tx) => {
      if ((await tx.get(marker(uid))).exists ||
          await activeDeletionOperation({firestore:db, transaction:tx, uid})) throw fail("failed-precondition");
      if (!confirmed.length) return [];
      const refs = confirmed.flatMap((c) => [c.ref,marker(c.uid)]);
      const latest = await tx.getAll(...refs);
      const leaving = await Promise.all(confirmed.map((c) =>
        activeDeletionOperation({firestore:db,transaction:tx,uid:c.uid})));
      return confirmed.flatMap((c,i) => latest[2*i].get("lookupKey") === c.key &&
        latest[2*i].get("eligible") === true && !latest[2*i+1].exists && !leaving[i] ? [positions.get(c.key)] : []);
    });
    return {matches: [...new Set(matches)].sort((a,b) => a-b)};
  };
}

module.exports = {CALLABLE_OPTIONS, createSpielprofilContacts, phoneDigest, verifiedPhone};
