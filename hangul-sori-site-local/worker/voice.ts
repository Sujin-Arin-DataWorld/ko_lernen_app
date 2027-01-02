import voices from "../app/journey/voices.json";
import own from "../app/journey/own-voices.json";

/**
 * Korean voices for the homepage. They are the ElevenLabs recordings of the app and stay in its
 * public Firebase Storage folder; the Worker fetches them, so a visitor's device never contacts Google.
 * Storage still holds older Google voices under the same kind of name. They are refused here.
 */
const STORAGE = "https://firebasestorage.googleapis.com/v0/b/ko-lernen-app.firebasestorage.app/o/";
const ELEVENLABS_SINCE = Date.parse("2026-12-27T00:00:00Z");
// Single syllables recorded again for the site, because the first takes sounded like a sigh.
const siteFiles: Record<string, string> = own;
const texts: Record<string, string[]> = voices;
const folder = (voice: string) => (voice === "male" ? "male" : "female");

async function storageAddress(voice: string, text: string) {
  const digest = await crypto.subtle.digest("SHA-1", new TextEncoder().encode(`${voice}|${text}`));
  const hash = [...new Uint8Array(digest)].map(byte => byte.toString(16).padStart(2, "0")).join("");
  return STORAGE + encodeURIComponent(`tts/v3/${folder(voice)}/${hash}.mp3`);
}

async function findRecording(text: string) {
  for (const voice of texts[text]) {
    const address = await storageAddress(voice, text);
    const details = await fetch(address);
    if (!details.ok) continue;
    const { timeCreated, metadata } = await details.json() as { timeCreated?: string; metadata?: { canonical?: string } };
    if (metadata?.canonical !== "true" || !(Date.parse(timeCreated ?? "") >= ELEVENLABS_SINCE)) continue;
    const audio = await fetch(`${address}?alt=media`);
    if (audio.ok) return audio.arrayBuffer();
  }
  return null;
}

function answer(body: ArrayBuffer | null, request: Request) {
  if (!body) return new Response("No recording", { status: 404, headers: { "cache-control": "public, max-age=600" } });
  const headers = new Headers({ "content-type": "audio/mpeg", "accept-ranges": "bytes", "cache-control": "public, max-age=86400" });
  // Safari only plays audio from servers that answer byte ranges.
  const range = /^bytes=(\d+)-(\d*)$/.exec(request.headers.get("range") ?? "");
  if (!range) return new Response(body, { headers });
  const start = Number(range[1]);
  const end = Math.min(range[2] ? Number(range[2]) : body.byteLength - 1, body.byteLength - 1);
  if (start > end) return new Response(null, { status: 416, headers: { "content-range": `bytes */${body.byteLength}` } });
  headers.set("content-range", `bytes ${start}-${end}/${body.byteLength}`);
  return new Response(body.slice(start, end + 1), { status: 206, headers });
}

export async function handleVoice(request: Request, assets: { fetch(request: Request): Promise<Response> }, ctx: { waitUntil(promise: Promise<unknown>): void }) {
  const url = new URL(request.url);
  if (url.pathname !== "/api/voice") return null;
  if (request.method !== "GET") return new Response("Method not allowed", { status: 405, headers: { allow: "GET" } });
  const text = url.searchParams.get("t") ?? "";
  if (!Object.hasOwn(texts, text)) return answer(null, request);
  if (Object.hasOwn(siteFiles, text)) {
    const file = await assets.fetch(new Request(`${url.origin}/journey/v/${siteFiles[text]}.mp3`));
    return answer(file.ok ? await file.arrayBuffer() : null, request);
  }
  const store = (globalThis as { caches?: { default?: Cache } }).caches?.default;
  const key = new Request(`${url.origin}/api/voice?t=${encodeURIComponent(text)}`);
  const kept = await store?.match(key);
  if (kept) return answer(kept.ok ? await kept.arrayBuffer() : null, request);
  try {
    const body = await findRecording(text);
    if (store) ctx.waitUntil(store.put(key, answer(body, new Request(key))));
    return answer(body, request);
  } catch {
    return new Response("Voice storage unavailable", { status: 502, headers: { "cache-control": "no-store" } });
  }
}
