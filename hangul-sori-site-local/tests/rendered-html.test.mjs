import assert from "node:assert/strict";
import test from "node:test";
import { assertDeletionPageContract } from "../scripts/deletion-page-contract.mjs";
import { assertStoreAccessCtas } from "../scripts/store-cta-contract.mjs";

test("renders finished site metadata", async () => {
  const releaseManifest = JSON.parse(
    await import("node:fs/promises").then(({ readFile }) =>
      readFile(new URL("../dist/release.json", import.meta.url), "utf8"),
    ),
  );
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("test", `${process.pid}-${Date.now()}`);
  const { default: worker } = await import(workerUrl.href);

  const response = await worker.fetch(
    new Request("http://localhost/", {
      headers: { accept: "text/html" },
    }),
    {
      ASSETS: {
        fetch: async () => new Response("Not found", { status: 404 }),
      },
    },
    {
      waitUntil() {},
      passThroughOnException() {},
    },
  );

  assert.equal(response.status, 200);
  assert.match(
    response.headers.get("content-type") ?? "",
    /^text\/html\b/i,
  );
  assert.equal(response.headers.get("x-content-type-options"), "nosniff");
  assert.equal(response.headers.get("x-frame-options"), "DENY");
  assert.equal(response.headers.get("referrer-policy"), "no-referrer");
  assert.match(response.headers.get("cache-control") ?? "", /no-store/i);
  assert.match(response.headers.get("cache-control") ?? "", /must-revalidate/i);
  assert.equal(response.headers.get("x-hangul-sori-release"), releaseManifest.releaseId);
  const html = await response.text();
  const visibleText = html.replace(/<[^>]+>/g, "").replace(/\s+/g, " ");
  assert.match(visibleText, /Learn Korean now\. Your hanok\?? ?opens later\./i);
  assert.match(visibleText, /Learn Korean and rebuild a forgotten house/);
  assert.match(visibleText, /Who do you want to be\?/);
  assert.doesNotMatch(html, /data-ko=/);
  assert.match(html, /name=["']theme-color["'][^>]*content=["']#1f7a6b["']/i);
  assert.doesNotMatch(html, /codex-preview/i);
  assert.match(html, /share\/cover-en\.jpg/i);
  assert.match(html, /hangul-sori-logo\.png/i);
  assert.match(html, /\/journey\/a\/gate\.webp/);
  assert.match(html, /icon-192\.png/i);
  assert.match(html, /G-6R9J2N1PCC/);
  assert.match(html, /id=["']Cookiebot["']/i);
  assert.match(html, /4693fd59-1476-40b9-b6f2-091898b6732e/i);
  assert.match(html, /type=["']text\/plain["'][^>]+data-cookieconsent=["']statistics["']/i);
  assert.match(html, /consent\.method\s*!==\s*["']explicit["']/i);
  assert.match(html, /cookie_expires:\s*15552000/i);
  assert.doesNotMatch(html, /<script[^>]+src=["']https:\/\/www\.googletagmanager\.com\/gtag\/js/i);
  assert.doesNotMatch(html, /id=["']CookieDeclaration["']/i);
  assert.doesNotMatch(html, /class=["'][^"']*analytics-consent/i);
  assert.match(html, /instagram\.com\/hangulsori_learnkorean/i);
  // iOS retains the invitation flow; Android reaches the public Play opt-in.
  assertStoreAccessCtas(html, "rendered home page");
  assert.match(html, /href=["']https:\/\/play\.google\.com\/apps\/testing\/com\.sujinarin\.ko_lernen_app["'][^>]*>[\s\S]*?Join the Android open test/i);
  assert.doesNotMatch(html, /href=["']https:\/\/testflight\.apple\.com/i);
  assert.match(html, /Request an iOS test invitation/i);
  assert.match(html, /id=["']tester-access["']/i);
  assert.match(html, /id=["']ios-tester-access["'][^>]*role=["']dialog["']/i);
  assert.doesNotMatch(html, /name=["']platform["']/i);
  assert.match(html, /name=["']focus["']/i);
  assert.match(html, /name=["']privacyAcknowledged["']/i);
  assert.match(html, /Send test application/i);
  assert.doesNotMatch(html, /mailto:[^"']*Testzugang/i);
  assert.doesNotMatch(html, /<button[^>]*class=["'][^"']*tester-submit[^"']*["'][^>]*disabled/i);
});

test("rejects stale or unexpected store CTA destinations", () => {
  const ios = '<a data-store-cta="ios" href="#ios-tester-access">iOS</a>';
  const android =
    '<a data-store-cta="android" href="https://play.google.com/apps/testing/com.sujinarin.ko_lernen_app" target="_blank" rel="noopener noreferrer">Android</a>';
  assert.doesNotThrow(() => assertStoreAccessCtas(ios + android, "test home"));
  assert.throws(() =>
    assertStoreAccessCtas(ios + android.replace(' target="_blank"', ''), "test home"),
  );
  assert.throws(() => assertStoreAccessCtas(ios + ios, "test home"));
  assert.throws(() =>
    assertStoreAccessCtas(
      ios + '<a data-store-cta="android" href="https://example.com">Android</a>',
      "test home",
    ),
  );
});

test("provides an accurate first-party consent panel with equal choices", async () => {
  const source = await import("node:fs/promises").then(({ readFile }) =>
    readFile(new URL("../app/privacy-consent-panel.tsx", import.meta.url), "utf8"),
  );
  assert.match(source, /Du entscheidest über Statistik/i);
  assert.match(source, /Nur notwendige/i);
  assert.match(source, /Statistik erlauben/i);
  assert.match(source, /submitCustomConsent\(false, nextStatistics, false\)/i);
  assert.match(source, /save\(true\)/i);
  assert.match(source, /runScripts/i);
  assert.doesNotMatch(source, /type="checkbox"/i);
  assert.doesNotMatch(source, /ads personalisation|social media partners/i);
});

test("keeps the DE and EN language switch available on mobile", async () => {
  const { readFile } = await import("node:fs/promises");
  const [siteSource, css] = await Promise.all([
    readFile(new URL("../app/site.tsx", import.meta.url), "utf8"),
    readFile(new URL("../app/globals.css", import.meta.url), "utf8"),
  ]);

  assert.match(siteSource, /className="locale-switch"[^>]+aria-label="Language"/i);
  assert.match(siteSource, /href="\/de">DE<\/Link>/i);
  assert.match(siteSource, /href="\/en">EN<\/Link>/i);
  assert.doesNotMatch(css, /\.locale-switch\s*\{\s*display:\s*none/i);
  assert.match(css, /@media\s*\(max-width:\s*360px\)[\s\S]*?\.nav-actions \.button-compact\s*\{\s*display:\s*none/i);
});

test("adds production-only CSP and HSTS headers", async () => {
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("security-headers", `${process.pid}-${Date.now()}`);
  const { default: worker } = await import(workerUrl.href);
  const response = await worker.fetch(
    new Request("https://www.hangul-sori.com/de", { headers: { accept: "text/html" } }),
    { ASSETS: { fetch: async () => new Response("Not found", { status: 404 }) } },
    { waitUntil() {}, passThroughOnException() {} },
  );

  assert.equal(response.status, 200);
  const csp = response.headers.get("content-security-policy") ?? "";
  assert.match(csp, /consent\.cookiebot\.com/);
  assert.match(csp, /frame-ancestors 'none'/);
  assert.match(csp, /script-src 'nonce-[^']+' 'strict-dynamic'/);
  assert.doesNotMatch(csp, /script-src[^;]*'unsafe-inline'/);
  assert.match(response.headers.get("strict-transport-security") ?? "", /max-age=63072000/);
  assert.match(response.headers.get("permissions-policy") ?? "", /camera=\(\)/);
  assert.match(response.headers.get("cache-control") ?? "", /no-store/i);
  const html = await response.text();
  assert.doesNotMatch(html, /<script(?![^>]*\snonce=)/i);
});

test("prevents edge rewriting only for the byte-verified gallery HTML", async () => {
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("gallery-no-transform", `${process.pid}-${Date.now()}`);
  const { default: worker } = await import(workerUrl.href);
  const galleryHtml = '<!doctype html><html><script src="app.js"></script></html>';
  const response = await worker.fetch(
    new Request("https://hangul-sori.com/hanok/construction/"),
    {
      ASSETS: {
        fetch: async () =>
          new Response(galleryHtml, {
            headers: { "content-type": "text/html; charset=UTF-8" },
          }),
      },
    },
    { waitUntil() {}, passThroughOnException() {} },
  );

  assert.equal(response.status, 200);
  assert.match(response.headers.get("cache-control") ?? "", /\bno-transform\b/);
  assert.match(response.headers.get("content-security-policy") ?? "", /script-src 'nonce-/);
  assert.match(await response.text(), /<script nonce="[^"]+" src="app\.js"/);

  const normalResponse = await worker.fetch(
    new Request("https://hangul-sori.com/de"),
    { ASSETS: { fetch: async () => new Response("Not found", { status: 404 }) } },
    { waitUntil() {}, passThroughOnException() {} },
  );
  assert.equal(normalResponse.status, 200);
  assert.doesNotMatch(normalResponse.headers.get("cache-control") ?? "", /\bno-transform\b/);
});

test("validates and emails a tester application without storing it", async () => {
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("tester-api", `${process.pid}-${Date.now()}`);
  const { default: worker } = await import(workerUrl.href);
  const sent = [];
  const env = {
    ASSETS: { fetch: async () => new Response("Not found", { status: 404 }) },
    TESTER_EMAIL: { send: async (message) => sent.push(message) },
    TESTER_RATE_LIMIT: { limit: async () => ({ success: true }) },
  };
  const payload = {
    locale: "de",
    name: "Test Person",
    email: "tester@example.com",
    platform: "ios",
    device: "iPhone 15",
    osVersion: "iOS 18",
    explanationLanguage: "de",
    koreanLevel: "hangul-learning",
    focus: ["hangul-reading", "pronunciation-listening"],
    notes: "I can test the first lessons.",
    ageConfirmed: true,
    commitment: true,
    privacyAcknowledged: true,
    website: "",
  };

  const response = await worker.fetch(
    new Request("http://localhost/api/tester-application", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "origin": "http://localhost",
        "x-hangul-sori-form": "tester-application",
      },
      body: JSON.stringify(payload),
    }),
    env,
    { waitUntil() {}, passThroughOnException() {} },
  );

  assert.equal(response.status, 201);
  assert.deepEqual(await response.json(), { ok: true });
  assert.equal(sent.length, 1);
  assert.equal(sent[0].to, "vjinny2@gmail.com");
  assert.equal(sent[0].replyTo, "tester@example.com");
  assert.match(sent[0].subject, /iPhone \/ iOS · DE/);
  assert.match(sent[0].text, /iPhone 15/);

  const legacyAndroid = await worker.fetch(
    new Request("http://localhost/api/tester-application", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "origin": "http://localhost",
        "x-hangul-sori-form": "tester-application",
      },
      body: JSON.stringify({ ...payload, platform: "android", device: "Pixel 8", osVersion: "Android 15" }),
    }),
    env,
    { waitUntil() {}, passThroughOnException() {} },
  );
  assert.equal(legacyAndroid.status, 409);
  assert.deepEqual(await legacyAndroid.json(), {
    ok: false,
    error: "android_open_test",
    joinUrl: "https://play.google.com/apps/testing/com.sujinarin.ko_lernen_app",
  });
  assert.equal(sent.length, 1);

  const rejected = await worker.fetch(
    new Request("http://localhost/api/tester-application", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "origin": "http://localhost",
        "x-hangul-sori-form": "tester-application",
      },
      body: JSON.stringify({ ...payload, privacyAcknowledged: false }),
    }),
    env,
    { waitUntil() {}, passThroughOnException() {} },
  );
  assert.equal(rejected.status, 400);
  assert.equal(sent.length, 1);
});

test("rejects tester submissions without a same-origin browser request", async () => {
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("tester-csrf", `${process.pid}-${Date.now()}`);
  const { default: worker } = await import(workerUrl.href);
  const sent = [];
  const response = await worker.fetch(
    new Request("https://www.hangul-sori.com/api/tester-application", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "x-hangul-sori-form": "tester-application",
      },
      body: JSON.stringify({}),
    }),
    {
      ASSETS: { fetch: async () => new Response("Not found", { status: 404 }) },
      TESTER_EMAIL: { send: async (message) => sent.push(message) },
    },
    { waitUntil() {}, passThroughOnException() {} },
  );

  assert.equal(response.status, 403);
  assert.equal(sent.length, 0);
});

test("reports production bindings and blocks tester POSTs on preview hosts", async () => {
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("tester-bindings", `${process.pid}-${Date.now()}`);
  const { default: worker } = await import(workerUrl.href);
  const sent = [];
  const limits = [];
  const env = {
    ASSETS: { fetch: async () => new Response("Not found", { status: 404 }) },
    TESTER_EMAIL: { send: async (message) => sent.push(message) },
    TESTER_RATE_LIMIT: { limit: async (options) => {
      limits.push(options);
      return { success: true };
    } },
  };

  const diagnostic = await worker.fetch(
    new Request("https://hangul-sori.com/api/tester-application"),
    env,
    { waitUntil() {}, passThroughOnException() {} },
  );
  assert.equal(diagnostic.status, 405);
  assert.equal(diagnostic.headers.get("x-hangul-sori-email-binding"), "ready");
  assert.equal(diagnostic.headers.get("x-hangul-sori-rate-limit-binding"), "ready");

  const preview = await worker.fetch(
    new Request("https://staging-hangul-sori.workers.dev/api/tester-application", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "origin": "https://staging-hangul-sori.workers.dev",
        "x-hangul-sori-form": "tester-application",
      },
      body: "{}",
    }),
    env,
    { waitUntil() {}, passThroughOnException() {} },
  );
  assert.equal(preview.status, 404);
  assert.equal(sent.length, 0);
  assert.equal(limits.length, 0);
});

test("fails closed when a production tester binding is missing", async () => {
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("tester-missing-binding", `${process.pid}-${Date.now()}`);
  const { default: worker } = await import(workerUrl.href);
  const sent = [];
  const response = await worker.fetch(
    new Request("https://hangul-sori.com/api/tester-application", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "origin": "https://hangul-sori.com",
        "x-hangul-sori-form": "tester-application",
      },
      body: "{}",
    }),
    {
      ASSETS: { fetch: async () => new Response("Not found", { status: 404 }) },
      TESTER_EMAIL: { send: async (message) => sent.push(message) },
    },
    { waitUntil() {}, passThroughOnException() {} },
  );

  assert.equal(response.status, 503);
  assert.deepEqual(await response.json(), { ok: false, error: "service_unavailable" });
  assert.equal(sent.length, 0);
});

test("renders every public route with the expected launch content", async () => {
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("routes", `${process.pid}-${Date.now()}`);
  const { default: worker } = await import(workerUrl.href);
  const routes = new Map([
    ["/de", "Lerne Koreanisch und bau ein vergessenes Haus wieder auf"],
    ["/en", "Learn Korean and rebuild a forgotten house"],
    ["/ko", "당신이 배우면, 집이 다시 섭니다"],
    ["/features", "Alle Funktionen"],
    ["/features?lang=en", "Everything in Hangul Sori"],
    ["/features?lang=ko", "한글소리의 모든 기능"],
    ["/support", "Direkter Kontakt"],
    ["/support?lang=en", "Contact us directly"],
    ["/support?lang=ko", "직접 문의하기"],
    ["/privacy", "Einwilligungsverwaltung mit Cookiebot"],
    ["/terms", "Kostenloser Start"],
    ["/account-deletion", "Dauerhafte Kontolöschung per E-Mail anfragen"],
    ["/impressum", "Anbieterkennzeichnung"],
    ["/impressum?lang=en", "Legal notice"],
    ["/impressum?lang=ko", "사업자 정보"],
    ["/press", "Hangul Sori in Kürze"],
  ]);

  for (const [path, expected] of routes) {
    const response = await worker.fetch(
      new Request(`http://localhost${path}`, { headers: { accept: "text/html" } }),
      { ASSETS: { fetch: async () => new Response("Not found", { status: 404 }) } },
      { waitUntil() {}, passThroughOnException() {} },
    );
    assert.equal(response.status, 200, `${path} should render`);
    const html = await response.text();
    const visibleText = html.replace(/<[^>]+>/g, "").replace(/\s+/g, " ");
    if (["/de", "/en", "/ko"].includes(path)) {
      assertStoreAccessCtas(html, path);
      assert.doesNotMatch(html, /name=["']platform["']/i);
    }
    if (path === "/account-deletion") {
      assertDeletionPageContract(html, { expectedLanguage: "de" });
    }
    assert.match(visibleText, new RegExp(expected, "i"), `${path} should contain its primary content`);
    if (path.startsWith("/impressum")) {
      assert.match(html, /Kurfürstenstraße 14/i);
      assert.match(html, /60486 Frankfurt am Main/i);
      assert.doesNotMatch(html, /Launch-Blocker|Platzhalter/i);
    }
  }
});

test("preserves the production plain-text 404 contract", async () => {
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("not-found", `${process.pid}-${Date.now()}`);
  const { default: worker } = await import(workerUrl.href);
  const response = await worker.fetch(
    new Request("https://hangul-sori.com/this-route-does-not-exist"),
    { ASSETS: { fetch: async () => new Response("Not found", { status: 404 }) } },
    { waitUntil() {}, passThroughOnException() {} },
  );

  assert.equal(response.status, 404);
  assert.match(response.headers.get("content-type") ?? "", /^text\/plain\b/i);
  assert.equal(await response.text(), "Not Found");
  assert.match(response.headers.get("content-security-policy") ?? "", /frame-ancestors 'none'/);
});
