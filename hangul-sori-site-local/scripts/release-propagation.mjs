const pause = (milliseconds) => new Promise((resolveWait) => setTimeout(resolveWait, milliseconds));

/**
 * A new Worker version reaches Cloudflare's servers one by one, so a single
 * matching answer proves little. Wait until every probe of several consecutive
 * rounds, on every origin, reports the expected release.
 */
export async function waitForSettledRelease({
  expected,
  origins,
  readRelease,
  rounds = 8,
  probesPerOrigin = 3,
  intervalMs = 2_000,
  timeoutMs = 180_000,
  sleep = pause,
  now = Date.now,
}) {
  const deadline = now() + timeoutMs;
  let settledRounds = 0;
  let lastOther = null;
  while (now() < deadline) {
    const seen = await Promise.all(
      origins.flatMap((origin) => Array.from({ length: probesPerOrigin }, () =>
        readRelease(origin).catch(() => null))),
    );
    const others = seen.filter((release) => release !== expected);
    settledRounds = others.length === 0 ? settledRounds + 1 : 0;
    if (others.length > 0) lastOther = others[0];
    if (settledRounds >= rounds) return;
    await sleep(intervalMs);
  }
  throw new Error(
    `Timed out waiting for release ${expected} on every server; last other answer: ${lastOther ?? "no release header"}.`,
  );
}

/** Repeats a request while a server that lags behind still answers with another release. */
export async function requestCurrentRelease({
  expected,
  deadline,
  send,
  intervalMs = 2_000,
  sleep = pause,
  now = Date.now,
}) {
  let response = await send();
  while (expected && now() < deadline) {
    const release = response.headers.get("x-hangul-sori-release")?.trim().toLowerCase();
    if (!release || release === expected) break;
    await response.body?.cancel();
    await sleep(intervalMs);
    response = await send();
  }
  return response;
}
