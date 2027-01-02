import assert from "node:assert/strict";
import test from "node:test";
import { requestCurrentRelease, waitForSettledRelease } from "../scripts/release-propagation.mjs";

const NEW = "a".repeat(40);
const OLD = "b".repeat(40);
const origins = ["https://one.example", "https://two.example"];

function clock() {
  let time = 0;
  return { now: () => time, sleep: async (milliseconds) => { time += milliseconds; } };
}
const answer = (release) => new Response("ok", { headers: { "x-hangul-sori-release": release } });

test("a lagging server restarts the wait instead of failing a good release", async () => {
  const answers = [NEW, NEW, NEW, OLD];
  let calls = 0;
  await waitForSettledRelease({
    expected: NEW, origins, probesPerOrigin: 1, rounds: 3, ...clock(),
    readRelease: async () => answers[calls++] ?? NEW,
  });
  assert.equal(calls, 10, "two mixed rounds, then three clean rounds on both origins");
});

test("a release that never settles is still rejected", async () => {
  await assert.rejects(
    waitForSettledRelease({
      expected: NEW, origins, ...clock(),
      readRelease: async (origin) => origin === origins[0] ? NEW : OLD,
    }),
    new RegExp(`last other answer: ${OLD}`),
  );
});

test("a request is repeated only while another release answers", async () => {
  const answers = [answer(OLD), answer(NEW)];
  const response = await requestCurrentRelease({
    expected: NEW, deadline: 10_000, ...clock(), send: async () => answers.shift(),
  });
  assert.equal(response.headers.get("x-hangul-sori-release"), NEW);
  const stuck = await requestCurrentRelease({
    expected: NEW, deadline: 10_000, ...clock(), send: async () => answer(OLD),
  });
  assert.equal(stuck.headers.get("x-hangul-sori-release"), OLD, "the caller's assertion must see the mismatch");
});
