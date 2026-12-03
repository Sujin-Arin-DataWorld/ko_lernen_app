"""Produce a pinned set of missing course keys without overwriting existing objects."""
import argparse
import array
import base64
import hashlib
import json
import math
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

if __package__:
    from . import generate_tts as tts
else:
    import generate_tts as tts


PILOTS = [
    ("01-final-consonant", "female", "옷이"),
    ("02-tense-onset", "female", "까"),
    ("03-listening-badge", "female", "안녕하세요. 저는 마리아예요. 회사원이에요."),
    ("04-counter-price", "male", "물은 칠백 원이에요. 사과 주스는 이천오백 원이에요."),
    ("05-interview-question", "male", "그럼 퇴사를 후회해요?"),
    ("06-interview-response", "female", "쉬기로 한 건 잘했어요. 아쉬운 건 나가기 전에 업무를 나눌 방법을 한 번도 물어보지 않았다는 거예요."),
]


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def save(path, data):
    temp = path.with_suffix(path.suffix + ".tmp")
    temp.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    temp.replace(path)


def direction(text, sites):
    if tts._min_duration_for(text):
        return "short-word-gate", None
    if text in ("일정이 어렵다는 말을 날짜를 바꿔 달라는 뜻으로 받아들이는 사람도 있다.",
                "설명회 설문에 따르면 응답자 스무 명 중 열두 명이 연봉보다 배울 기회를 우선했다."):
        # The first take had 371 ms before a reliably audible onset.
        return 0.98, None
    phrases = {
        "우리 집은 돌잔치 때 식당을 빌리는 대신 집에서 국수를 먹었어요. 먼 친척께는":
            "우리 집은 돌잔치 때 식당을 빌리는 대신 집에서 국수를 먹었어요. [pause short] 먼 친척께는",
        "쉬기로 한 건 잘했어요. 아쉬운 건": "쉬기로 한 건 잘했어요. [pause short] 아쉬운 건",
    }
    for boundary, marked in phrases.items():
        if boundary in text:
            return 1.0, text.replace(boundary, marked)
    if "L01.G02" in sites or "L01.U01.recall" in sites:
        return 0.94, None
    if any(s.startswith(("L01.", "L02.")) and s.endswith((".recall", ".transfer")) for s in sites):
        return 0.97, None
    if "L08.G01" in sites or "L10.G02" in sites:
        return 0.97, None
    return 1.0, None


def usages(course, intro, words, roleplay, scenario_cues):
    result = {}

    def add(voice, text, uid):
        result.setdefault((voice, text), set()).add(uid)

    syllable = intro["introduction"]["firstSyllable"]
    add(tts.auto_voice(syllable), syllable, "L00.story")
    for level in course["levels"]:
        items = list(level["gate"]["items"])
        for unit in level["units"]:
            for line in unit["lessonAudio"]:
                add(line["voice"], line["textKo"], unit["id"] + ".lesson")
            for reading in unit.get("reading", []):
                for line in reading["audio"]:
                    add(line["voice"], line["textKo"], unit["id"] + ".reading")
            for sentence in unit.get("sentenceGame", []):
                text = sentence["targetKo"]
                add(tts.auto_voice(text), text, sentence["id"])
            items.extend(unit["items"])
            items.extend(unit.get("objectivePractice", []))
            for evidence in unit.get("wordExamples", {}).values():
                if phrase := evidence.get("phrase"):
                    add(tts.auto_voice(phrase), phrase, unit["id"] + ".word_web")
        for task in items:
            for line in (*task.get("audio", []), *task.get("modelAudio", []),
                         *task.get("partnerAudio", [])):
                add(line["voice"], line["textKo"], task["id"])
    for uid, line in tts.course_conversation_audio(roleplay, scenario_cues):
        add(line["voice"], line["textKo"], uid)
    for uid, cards in words.items():
        for card in cards:
            add(card.get("voice") or tts.auto_voice(card["ko"]), card["ko"], uid + ".word")
    return result


def metrics(path):
    decoded = subprocess.run(
        ["ffmpeg", "-v", "error", "-threads", "1", "-i", str(path),
         "-ac", "1", "-ar", "24000", "-f", "f32le", "-"],
        capture_output=True, check=True,
    )
    samples = array.array("f", decoded.stdout)
    if sys.byteorder != "little":
        samples.byteswap()
    if not samples or not all(math.isfinite(x) for x in samples):
        raise ValueError(f"{path.name}: empty or invalid decoded samples")
    peak = max(abs(x) for x in samples)
    duration = len(samples) / 24000
    peak_db = 20 * math.log10(max(peak, 1e-10))
    start = next((i for i, x in enumerate(samples) if abs(x) > 0.006), len(samples))
    run = longest = 0
    for x in samples:
        run = run + 1 if abs(x) >= 1.0 else 0
        longest = max(longest, run)
    if duration < 0.15 or peak_db < -30 or longest >= 5 or start / 24000 > 0.35:
        raise ValueError(f"{path.name}: duration {duration:.3f}, peak {peak_db:.2f} dBFS, "
                         f"clipped samples in a row {longest}, onset {start / 24000:.3f}s")
    data = path.read_bytes()
    return {"size": len(data), "seconds": round(duration, 3), "leadingSeconds": round(start / 24000, 3),
            "peakDbfs": round(peak_db, 3), "maxClippedRun": longest,
            "md5": base64.b64encode(hashlib.md5(data).digest()).decode(),
            "sha256": hashlib.sha256(data).hexdigest()}


def produce(entry, root, token):
    file = root / entry["cachePath"]
    file.parent.mkdir(parents=True, exist_ok=True)
    if not file.exists():
        if entry["rate"] == "short-word-gate":
            raw = tts.synth(token, entry["voice"], entry["text"])
        else:
            raw = tts._synth_raw(token, tts.VOICES[entry["voice"]], entry["text"],
                                 entry["rate"], markup=entry["markup"])
        temp = file.with_suffix(".take.mp3")
        temp.write_bytes(raw)
        # Frame-copy removes long encoder silence at the edges without changing internal pauses.
        tts.polish_tts.handle(str(temp), dry_run=False)
        evidence = metrics(temp)
        temp.replace(file)
    else:
        evidence = metrics(file)
    return {**entry, **evidence}


def cloud_json(request):
    for attempt in range(5):
        try:
            with urllib.request.urlopen(request, timeout=60) as response:
                return json.load(response)
        except urllib.error.HTTPError as error:
            if attempt == 4 or error.code not in (429, 500, 502, 503, 504):
                raise
        time.sleep(2 ** attempt)


def encoded(value):
    return urllib.parse.quote(value, safe="")


def upload(entry, root, token):
    name = entry["cachePath"]
    headers = {"Authorization": f"Bearer {token}", "Content-Type": "audio/mpeg"}
    url = f"https://storage.googleapis.com/upload/storage/v1/b/{tts.BUCKET}/o"
    url += "?" + urllib.parse.urlencode({"uploadType": "media", "name": name, "ifGenerationMatch": 0})
    try:
        created = cloud_json(urllib.request.Request(url, (root / name).read_bytes(), headers, method="POST"))
    except urllib.error.HTTPError as error:
        if error.code != 412:
            raise
        created = None
    verify_url = f"https://storage.googleapis.com/storage/v1/b/{tts.BUCKET}/o/{encoded(name)}"
    metadata = cloud_json(urllib.request.Request(verify_url + "?fields=name,size,md5Hash,generation", headers=headers))
    if metadata["md5Hash"] != entry["md5"] or int(metadata["size"]) != entry["size"]:
        raise ValueError(f"Object differs from verified local bytes: {name}")
    return {**entry, "remoteGeneration": metadata["generation"], "created": created is not None}


def playback_read(entry, root, token):
    """Fetch actual stored audio, verify server MD5 and decode every frame."""
    name = entry["cachePath"]
    url = f"https://storage.googleapis.com/storage/v1/b/{tts.BUCKET}/o/{encoded(name)}?alt=media"
    request = urllib.request.Request(url, headers={"Authorization": f"Bearer {token}"})
    for attempt in range(5):
        try:
            with urllib.request.urlopen(request, timeout=60) as response:
                body = response.read()
                hashes = response.headers.get("x-goog-hash", "")
                generation = response.headers["x-goog-generation"]
            break
        except urllib.error.HTTPError as error:
            if attempt == 4 or error.code not in (429, 500, 502, 503, 504):
                raise
            time.sleep(2 ** attempt)
    md5 = base64.b64encode(hashlib.md5(body).digest()).decode()
    if "md5=" + md5 not in hashes or len(body) < tts.MIN_REMOTE_MP3_BYTES:
        raise ValueError(f"{name}: remote content verification failed")
    file = root / "playback-read" / name
    file.parent.mkdir(parents=True, exist_ok=True)
    file.write_bytes(body)
    decoded = subprocess.run(["ffmpeg", "-v", "error", "-xerror", "-threads", "1",
                              "-i", str(file), "-ac", "1", "-ar", "24000", "-f", "s16le", "-"],
                             check=True, capture_output=True)
    if not decoded.stdout or not any(decoded.stdout):
        raise ValueError(f"{name}: no decoded audio")
    return {**entry, "size": len(body), "md5": md5, "generation": generation,
            "decodedSeconds": round(len(decoded.stdout) / 48000, 3)}


def parallel(rows, fn, output):
    finished, errors = [], []
    with ThreadPoolExecutor(max_workers=6) as pool:
        futures = {pool.submit(fn, row): row for row in rows}
        for i, future in enumerate(as_completed(futures), 1):
            entry = futures[future]
            try:
                finished.append(future.result())
            except Exception as error:
                errors.append({"path": entry["cachePath"], "text": entry["text"], "error": str(error)})
            if i % 30 == 0:
                print(f"{i}/{len(rows)} processed; {len(errors)} errors", flush=True)
    finished.sort(key=lambda e: e["cachePath"])
    save(output, {"files": finished, "errors": errors})
    if errors:
        raise RuntimeError(f"{len(errors)} errors in {output}; first: {errors[0]}")
    return finished


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["plan", "pilot", "produce", "upload", "verify-all"])
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--approved-list", type=Path,
                        help="Pinned list of authorized (voice, exact text) pairs")
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    data = Path(tts.ROOT) / "assets/data"
    sites = usages(load(data / "course_practice_units.json"), load(data / "hangul_l00.json"),
                   load(data / "course_practice_words.json"), load(data / "course_intro_roleplay.json"),
                   load(data / "course_scenario_cues.json"))
    if args.action == "verify-all":
        rows = [{"voice": v, "text": text, "cachePath": tts.cache_relative_path(v, text)}
                for v, text in sites]
        token = tts.token()
        parallel(rows, lambda e: playback_read(e, args.out, token), args.out / "all-playback-verification.json")
        print(f"{len(rows)} remote course files downloaded, hash checked and decoded")
        return
    if args.approved_list is None:
        parser.error("--approved-list is required for this action")
    approved = load(args.approved_list)
    if len(approved) != len({tuple(pair) for pair in approved}):
        raise ValueError("Duplicate authorized key")
    plan = []
    for voice, text in approved:
        uses = sorted(sites[(voice, text)])
        rate, markup = direction(text, uses)
        plan.append({"cachePath": tts.cache_relative_path(voice, text), "text": text,
                     "voice": voice, "sites": uses, "rate": rate, "markup": markup})
    path = args.out / "direction.json"
    if args.action == "plan":
        save(path, plan)
        print(f"{len(plan)} direction records in {path}")
        return
    if load(path) != plan:
        raise ValueError("Review and freeze the changed production plan first")
    token = tts.token()
    if args.action == "upload":
        sources = load(args.out / "local-verification.json")
        if sources["errors"] or {e["cachePath"] for e in sources["files"]} != {e["cachePath"] for e in plan}:
            raise ValueError("Incomplete local validation")
        out = parallel(sources["files"], lambda e: upload(e, args.out, token), args.out / "remote-verification.json")
        print(f"{len(out)} verified remote objects; {sum(e['created'] for e in out)} created")
        return
    is_pilot = args.action == "pilot"
    selected = {(v, text): name for name, v, text in PILOTS}
    if is_pilot:
        plan = [e for e in plan if (e["voice"], e["text"]) in selected]
        if len(plan) != len(selected):
            raise ValueError("Pilot is not within the frozen batch")
    output = "pilot-verification.json" if is_pilot else "local-verification.json"
    rows = parallel(plan, lambda e: produce(e, args.out, token), args.out / output)
    if is_pilot:
        samples = args.out / "samples"
        samples.mkdir(exist_ok=True)
        for row in rows:
            dest = samples / (selected[(row["voice"], row["text"])] + ".mp3")
            shutil.copyfile(args.out / row["cachePath"], dest)
    print(f"{len(rows)} decoded and checked in {args.out}")


if __name__ == "__main__":
    main()
