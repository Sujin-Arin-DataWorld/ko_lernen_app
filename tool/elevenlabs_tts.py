"""ElevenLabs v4 로 앱 음성을 새로 합성한다 (로컬 저장만, 업로드 없음).

목소리(2026-12-27 Jin 청취 확정): 여성 sehee, 남성 KO Calm, 한글 글자는 전부 sehee.
말뭉치는 generate_tts.collect() 그대로이고, 파일 경로도 앱 키 규칙과 같다.

    python tool/elevenlabs_tts.py                      # 분량·예상 비용만 (무료)
    python tool/elevenlabs_tts.py --go --max-chars 3000   # 3,000자만 시험 합성
    python tool/elevenlabs_tts.py --scope cast --go --max-chars 50000  # 시나리오 대사

--scope stable(기본)은 단어·예문·글자, cast 는 시나리오 대사(등장인물은 각자
목소리, 점원 같은 역할은 sehee/KO Calm), rest 는 나머지, all 은 전부다.
수진·크리스티안은 본인 목소리를 쓸 예정이라 CAST 의 id 가 None 인 동안 건너뛴다.
등장인물 클립은 _elevenlabs/cast/{인물}/ 에 저장한다. 앱은 아직 여성·남성 키만
알아서, 이 클립을 재생하려면 앱·함수에 인물별 키를 넣어야 한다.
끊겨도 같은 명령으로 이어서 하며, 있는 파일은 건너뛴다.
API 키는 환경변수 ELEVENLABS_API_KEY 또는 .env. ffmpeg 필요.

짧은 글자·단어는 따로 읽히면 흔들려서 여러 개를 한 번에 읽힌 뒤 무음에서 자른다.
조각 수가 맞지 않으면 버리고 반으로 나눠 다시 읽힌다. 틀린 짝으로 저장하지 않는다.
"""
import argparse
import array
import csv
import glob
import hashlib
import json
import math
import os
import re
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tool import generate_tts as G  # noqa: E402

VOICES = {"female": "jtpXJKfc8wz06n9OW6cG", "male": "L4az9Gb378GIycFl2nAB"}
CAST = {
    "sujin": None,  # Jin 본인 목소리 예정
    "christian": None,  # Christian 본인 목소리 예정
    "maya": "bQlkYuipD5BHEhntA5iz",  # JY Trendy
    "hyuna": "y5f7HlwtZW6hFLxr7puu",  # Jin - Natural & Friendly
    "andrea": "HCCfthU951yGEv1opAki",  # Soyeon
    "lena": "nMMuB1GJKX8pVED6FALk",  # Haeun
    "daniel": "xsfFw9plbX0VhNMhHgl1",  # Apollo
    "minho": "pb3lVZVjdFWbkhPKlelB",  # Harry Kim
    "dongsun": "qNaZx6wRiQJf4VSKTneI",  # Mrs. Kim
    "byeongcheol": "FQ3MuLxZh0jHcZmA5vW1",  # Do Hyeon
    "jun": "5V2uWsOsumN3Tb0gFgeS",  # Minjun
}
MODEL = "eleven_v4"
OUT = os.path.join(G.OUT, "_elevenlabs")
SHORT = 8  # 이 길이 이하는 묶어서 읽힌다
BATCH = 40
SEP = "\n\n"
RATE_USD = 0.08 / 1000
NAMES = re.compile("크리스티안|마야|현아|안드레아|레나|다니엘|민호|병철|동선 씨")


class Budget(Exception):
    """--max-chars 도달."""


def _strings(node):
    if isinstance(node, str):
        yield node.strip()
    elif isinstance(node, dict):
        for value in node.values():
            yield from _strings(value)
    elif isinstance(node, list):
        for value in node:
            yield from _strings(value)


def _load(name):
    with open(os.path.join(G.ROOT, "assets", "data", name), encoding="utf-8") as fh:
        return json.load(fh)


def hangul_texts():
    """글자 카드와 한글 입문 수업에서 읽는 글자·단어."""
    texts = {chr(0xAC00 + (i * 21 + 18) * 28) for i in range(19)}
    texts |= {chr(0xAC00 + (11 * 21 + i) * 28) for i in range(21)}
    texts |= set(_strings(_load("hangul_foundation.json").get("lessons", [])))
    with open(os.path.join(G.ROOT, "lib/data/hangul_data.dart"), encoding="utf-8") as fh:
        texts |= set(re.findall(r"Syllable\(\s*'([가-힣])'", fh.read()))
    return {t for t in texts if re.fullmatch("[가-힣]{1,3}", t)}


def scenario_texts():
    texts = set()
    for path in glob.glob(os.path.join(G.ROOT, "assets/data/scenarios_*.json")):
        for scene in _load(os.path.basename(path))["scenarios"]:
            texts |= {line["ko"].strip() for line in scene["dialog"]}
            texts |= set(_strings(scene.get("quests", [])))
    return texts | set(_strings(_load("listening_lessons.json")))


def vocab_texts():
    path = os.path.join(G.ROOT, "assets/data/korean_vocab.csv")
    with open(path, encoding="utf-8-sig", newline="") as fh:
        return {(row.get(k) or "").strip() for row in csv.DictReader(fh)
                for k in ("korean", "example_korean")}


def cast_pairs():
    """장면 대사. 등장인물은 (인물 id, 문장), 역할은 앱 키 (female/male, 문장)."""
    voices = G.load_scenario_character_voices(G.ROOT)
    spoken_by = set()
    for path in glob.glob(os.path.join(G.ROOT, "assets/data/scenarios_*.json")):
        for scene in _load(os.path.basename(path))["scenarios"]:
            for line in scene["dialog"]:
                who = line["speaker"].strip().lower()
                user = who == "user"
                if user:
                    who = str(scene.get("playerCharacterId") or "").strip().lower()
                fallback = voices.get(who, "female" if user else "male")
                spoken_by.add((who if who in CAST else fallback, line["ko"].strip()))
    return {pair for pair in spoken_by if pair[1]}


def select(scope):
    cast = cast_pairs()
    if scope == "cast":
        return sorted(cast)
    pairs = sorted(set(G.collect()))
    if scope == "all":
        return sorted(cast | set(select("stable")) | set(select("rest")))
    keep = hangul_texts() | vocab_texts()
    scenes = scenario_texts()
    stable = [p for p in pairs if not NAMES.search(p[1])
              and (p[1] in keep or p[1] not in scenes)]
    if scope == "stable":
        return stable
    done = set(stable) | cast
    lines = {text for _, text in cast}
    return [p for p in pairs if p not in done and p[1] not in lines]


def out_path(pair):
    voice, text = pair
    if voice in CAST:
        digest = hashlib.sha1(f"{voice}|{text}".encode("utf-8")).hexdigest()
        return os.path.join(OUT, "cast", voice, digest + ".mp3")
    return os.path.join(OUT, *G.cache_relative_path(*pair).split("/"))


def spoken(text):
    return text if text[-1] in ".?!…~" else text + "."


def plan(pairs):
    """[(목소리 id, [pair, …])]. 짧은 것은 묶고 나머지는 하나씩."""
    letters = hangul_texts()
    groups, jobs = {}, []
    for pair in pairs:
        voice, text = pair
        if voice in CAST:  # 대사는 억양이 살아야 해서 묶지 않는다
            jobs.append((CAST[voice], [pair]))
            continue
        letter = text in letters
        vid = VOICES["female"] if letter else VOICES[voice]
        if letter or len(text) <= SHORT:
            groups.setdefault((not letter, vid), []).append(pair)
        else:
            jobs.append((vid, [pair]))
    batched = []
    for (_, vid), items in sorted(groups.items()):
        # 같은 글자의 여성·남성 키는 한 묶음에서 한 번만 읽는다.
        by_text = {}
        for pair in items:
            by_text.setdefault(pair[1], []).append(pair)
        texts = list(by_text)
        for i in range(0, len(texts), BATCH):
            batched.append((vid, [p for t in texts[i:i + BATCH] for p in by_text[t]]))
    return batched + jobs


def _unique(pairs):
    return list(dict.fromkeys(text for _, text in pairs))


def script(texts):
    return SEP.join(spoken(t) for t in texts)


def synth(key, vid, text, stable):
    body = {"text": text, "model_id": MODEL, "language_code": "ko"}
    if stable:
        body["voice_settings"] = {"stability": 0.8}
    url = f"https://api.elevenlabs.io/v1/text-to-speech/{vid}?output_format=mp3_44100_128"
    for attempt in range(7):
        request = urllib.request.Request(
            url, json.dumps(body).encode("utf-8"),
            {"xi-api-key": key, "Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(request, timeout=180) as response:
                return response.read()
        except urllib.error.HTTPError as error:
            detail = error.read().decode("utf-8", "replace")[:300]
            if error.code not in (429, 500, 502, 503, 504) or "quota" in detail:
                raise SystemExit(f"ElevenLabs {error.code}: {detail}")
        except (urllib.error.URLError, TimeoutError) as error:
            # 응답을 못 받은 요청은 과금됐을 수 있어 한 번만 다시 보낸다.
            if attempt:
                raise SystemExit(f"연결 실패: {error}")
        time.sleep(min(60, 3 * 2 ** attempt))
    raise SystemExit("요청 제한이 계속됩니다. 잠시 뒤 같은 명령으로 이어서 하세요.")


def loudness(path):
    raw = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", "16000",
         "-f", "s16le", "-"], capture_output=True, check=True).stdout
    samples = array.array("h", raw[: len(raw) // 2 * 2])
    levels = []
    for i in range(0, len(samples) - 159, 160):  # 10ms
        mean = sum(s * s for s in samples[i:i + 160]) / 160
        levels.append(10 * math.log10(mean / 32768 ** 2 + 1e-12))
    return levels


def segments(levels, floor, gap):
    out, start, last = [], None, None
    for i, level in enumerate(levels):
        if level <= floor:
            continue
        if start is None:
            start = i
        elif i - last > gap * 100:
            out.append((start, last))
            start = i
        last = i
    if start is not None:
        out.append((start, last))
    return [(a / 100, (b + 1) / 100) for a, b in out if b - a >= 5]


def split(levels, count):
    """무음에서 정확히 count 조각으로 나뉘는 기준이 두 개 이상일 때만 돌려준다."""
    found = [cut for gap in (.2, .25, .3, .35, .4) for floor in (-50, -45, -40)
             if len(cut := segments(levels, floor, gap)) == count]
    return found[len(found) // 2] if len(found) >= 2 else None


def write_clip(source, target, start, end):
    os.makedirs(os.path.dirname(target), exist_ok=True)
    partial = target + ".part.mp3"
    subprocess.run(
        ["ffmpeg", "-v", "error", "-y", "-i", source, "-ss", f"{start:.3f}",
         "-t", f"{end - start:.3f}", "-af",
         f"afade=t=in:st={start:.3f}:d=0.008,"
         f"afade=t=out:st={max(start, end - .03):.3f}:d=0.03",
         "-b:a", "128k", partial], check=True)
    os.replace(partial, target)


class Runner:
    def __init__(self, key, limit, synth_fn=synth):
        self.key, self.limit, self.synth = key, limit, synth_fn
        self.used = self.saved = 0
        self.odd = []

    def run(self, vid, pairs):
        texts = _unique(pairs)
        text = script(texts)
        if self.used + len(text) > self.limit:
            raise Budget
        self.used += len(text)
        short = len(texts) > 1 or len(texts[0]) <= SHORT
        audio = self.synth(self.key, vid, text, short)
        with tempfile.TemporaryDirectory() as tmp:
            source = os.path.join(tmp, "take.mp3")
            with open(source, "wb") as fh:
                fh.write(audio)
            levels = loudness(source)
            total = len(levels) / 100
            if len(texts) == 1:
                whole = segments(levels, -45, 99)
                cuts = whole if whole else None
            else:
                cuts = split(levels, len(texts))
            if cuts:
                for i, item in enumerate(texts):
                    a, b = cuts[i]
                    before = cuts[i - 1][1] if i else 0
                    after = cuts[i + 1][0] if i + 1 < len(cuts) else total
                    span = max(a - .05, (before + a) / 2), min(b + .12, (b + after) / 2)
                    syllables = len(re.findall("[가-힣]", item)) or 1
                    if not .06 <= (b - a) / syllables <= .75:
                        self.odd.append((item, round(b - a, 2)))
                    for pair in pairs:
                        if pair[1] == item:
                            write_clip(source, out_path(pair), *span)
                            self.saved += 1
                return
        if len(texts) == 1:
            self.odd.append((texts[0], "소리 없음"))
            return
        half = len(texts) // 2
        for part in (set(texts[:half]), set(texts[half:])):
            self.run(vid, [p for p in pairs if p[1] in part])


def api_key():
    key = os.environ.get("ELEVENLABS_API_KEY", "").strip()
    path = os.path.join(G.ROOT, ".env")
    if not key and os.path.exists(path):
        with open(path, encoding="utf-8-sig") as fh:
            for line in fh:
                name, _, value = line.partition("=")
                if name.strip() == "ELEVENLABS_API_KEY":
                    key = value.strip().strip("'\"")
    return key


def main(argv=None):
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description="ElevenLabs v4 로컬 합성")
    parser.add_argument("--scope", choices=("stable", "cast", "rest", "all"), default="stable")
    parser.add_argument("--go", action="store_true", help="실제로 합성 (크레딧 사용)")
    parser.add_argument("--max-chars", type=int, help="이번에 쓸 최대 글자 수")
    args = parser.parse_args(argv)
    if args.go and not args.max_chars:
        parser.error("--go 에는 --max-chars 가 필요합니다")

    selected = select(args.scope)
    waiting = [p for p in selected if p[0] in CAST and not CAST[p[0]]]
    skip = set(waiting)
    selected = [p for p in selected if p not in skip]
    todo = [p for p in selected if not os.path.exists(out_path(p))]
    jobs = plan(todo)
    chars = sum(len(script(_unique(pairs))) for _, pairs in jobs)
    print(f"범위 {args.scope}: 클립 {len(selected):,}개, 남은 클립 {len(todo):,}개")
    print(f"요청 {len(jobs):,}번, 약 {chars:,}자, API 단가로 약 ${chars * RATE_USD:.2f}")
    if waiting:
        names = ", ".join(sorted({voice for voice, _ in waiting}))
        print(f"목소리를 기다리는 대사 {len(waiting):,}개는 건너뜁니다 ({names})")
    if not args.go:
        print("분량만 확인했습니다. 합성하려면 --go --max-chars N")
        return 0
    key = api_key()
    if not key:
        raise SystemExit("ELEVENLABS_API_KEY 가 없습니다 (.env 에 넣어 주세요)")
    runner = Runner(key, args.max_chars)
    try:
        for i, (vid, pairs) in enumerate(jobs, 1):
            runner.run(vid, pairs)
            if i % 25 == 0:
                print(f"  {i:,}/{len(jobs):,}  저장 {runner.saved:,}개  {runner.used:,}자")
    except Budget:
        print(f"--max-chars {args.max_chars:,} 에 도달해 멈춥니다.")
    finally:
        print(f"저장 {runner.saved:,}개, 사용 약 {runner.used:,}자 → {OUT}")
        if runner.odd:
            os.makedirs(OUT, exist_ok=True)
            report = os.path.join(OUT, "check_these.csv")
            with open(report, "a", encoding="utf-8-sig", newline="") as fh:
                csv.writer(fh).writerows(runner.odd)
            print(f"들어볼 것 {len(runner.odd)}개 → {report}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
