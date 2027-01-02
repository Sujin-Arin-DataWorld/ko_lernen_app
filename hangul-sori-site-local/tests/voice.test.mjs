import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { readFile } from "node:fs/promises";
import test from "node:test";

const { default: worker } = await import(new URL("../dist/server/index.js?voice", import.meta.url).href);
const sha = (voice, text) => createHash("sha1").update(`${voice}|${text}`).digest("hex");
const audio = new Uint8Array([1, 2, 3, 4, 5, 6]);

async function ask(text, stored, headers = {}) {
  const original = globalThis.fetch;
  const asked = [];
  globalThis.fetch = async (input) => {
    const url = new URL(String(input?.url ?? input));
    asked.push(url.href);
    const file = stored[decodeURIComponent(url.pathname.split("/o/")[1])];
    if (!file) return new Response("{}", { status: 404 });
    return url.searchParams.get("alt") === "media" ? new Response(audio) : Response.json(file);
  };
  try {
    const response = await worker.fetch(
      new Request(`http://localhost/api/voice?t=${encodeURIComponent(text)}`, { headers }),
      { ASSETS: { fetch: async () => new Response("Not found", { status: 404 }) } },
      { waitUntil() {}, passThroughOnException() {} },
    );
    return { response, asked };
  } finally {
    globalThis.fetch = original;
  }
}
const recorded = { timeCreated: "2026-12-28T15:47:25Z", metadata: { canonical: "true" } };

test("plays an ElevenLabs recording of the app", async () => {
  const { response } = await ask("구", { [`tts/v3/female/${sha("female", "구")}.mp3`]: recorded });
  assert.equal(response.status, 200);
  assert.equal(response.headers.get("content-type"), "audio/mpeg");
  assert.deepEqual(new Uint8Array(await response.arrayBuffer()), audio);
});

test("refuses the older Google voices in the same folder", async () => {
  const path = `tts/v3/female/${sha("female", "가")}.mp3`;
  for (const file of [
    { timeCreated: "2026-08-11T22:35:56Z", metadata: { canonical: "true" } },
    { timeCreated: "2026-12-28T22:35:56Z", metadata: {} },
  ]) {
    const { response, asked } = await ask("가", { [path]: file });
    assert.equal(response.status, 404);
    assert.ok(asked.every(url => !url.includes("alt=media")));
  }
});

test("only fetches texts of the homepage and answers byte ranges for Safari", async () => {
  const unknown = await ask("아무 말", {});
  assert.equal(unknown.response.status, 404);
  assert.equal(unknown.asked.length, 0);
  const { response } = await ask("어", { [`tts/v3/female/${sha("female", "어")}.mp3`]: recorded }, { range: "bytes=0-1" });
  assert.equal(response.status, 206);
  assert.equal(response.headers.get("content-range"), "bytes 0-1/6");
  assert.equal((await response.arrayBuffer()).byteLength, 2);
});

test("never falls back to the voice of the device", async () => {
  const source = await readFile(new URL("../app/journey/start.js", import.meta.url), "utf8");
  assert.doesNotMatch(source, /speechSynthesis|SpeechSynthesisUtterance/);
});

test("plays the site's own takes of 아, 마 and 하 instead of the stored ones", async () => {
  const own = JSON.parse(await readFile(new URL("../app/journey/own-voices.json", import.meta.url), "utf8"));
  assert.deepEqual(Object.keys(own), ["아", "마", "하"]);
  for (const [text, name] of Object.entries(own)) {
    const file = await readFile(new URL(`../public/journey/v/${name}.mp3`, import.meta.url));
    const asked = [];
    const response = await worker.fetch(
      new Request(`http://localhost/api/voice?t=${encodeURIComponent(text)}`, { headers: { range: "bytes=0-1" } }),
      { ASSETS: { fetch: async request => { asked.push(new URL(request.url).pathname); return new Response(file); } } },
      { waitUntil() {}, passThroughOnException() {} },
    );
    assert.equal(response.status, 206);
    assert.equal(response.headers.get("content-range"), `bytes 0-1/${file.length}`);
    assert.deepEqual(asked, [`/journey/v/${name}.mp3`]);
  }
});
