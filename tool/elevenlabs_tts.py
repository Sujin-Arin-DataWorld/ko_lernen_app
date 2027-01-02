"""ElevenLabs v4 로 앱 음성을 새로 합성하고, 따로 시키면 Storage 에 올린다.

목소리(2026-12-27 Jin 청취 확정): 여성 sehee, 남성 KO Calm, 한글 글자는 전부 sehee.
말뭉치는 generate_tts.collect() 그대로이고, 파일 경로도 앱 키 규칙과 같다.

    python tool/elevenlabs_tts.py                      # 분량·예상 비용만 (무료)
    python tool/elevenlabs_tts.py --go --max-chars 3000   # 3,000자만 시험 합성
    python tool/elevenlabs_tts.py --scope word --go --max-chars 15000  # 단어
    python tool/elevenlabs_tts.py --scope cast --go --max-chars 50000  # 시나리오 대사
    python tool/elevenlabs_tts.py --scope word --upload  # 녹음한 것만 앱 저장소에 올리기

--scope word 는 단어, example 은 예문(둘 다 낮은 레벨부터), stable(기본)은
단어·예문·글자, cast 는 시나리오 대사(등장인물은 각자
목소리, 점원 같은 역할은 sehee/KO Calm), rest 는 나머지, all 은 전부다.
course 는 수업 문장이고, 아직 음성이 없는 문장부터 만든다.
site 는 홈페이지 글자와 문장이다. 올리면 홈페이지가 하루 안에 알아서 들려준다.
missing 은 앱이 쓰는데 Storage 에 아직 없는 것만이다 (gcloud 로그인 사용).
old 는 앱이 쓰는데 아직 예전 목소리인 것이다. 장면·듣기 대사를 쉬운 레벨부터,
그다음 빈칸 문장, 나머지, 글자 순서라서 크레딧이 모자라면 중요한 것부터 끝난다.
CAST 의 id 가 None 인 인물은 건너뛴다.
등장인물 클립은 _elevenlabs/cast/{인물}/ 에 저장하고, 앱 저장소에는
sha1("{인물}|{문장}") 이름으로 여성·남성 폴더에 올린다.
새 인물을 녹음하면 CAST 와 generate_tts.CAST_VOICES,
lib/services/tts_cast_voices.dart 에 같이 넣고 manifest 를 다시 만든다.
--upload 는 합성하지 않는다. check_these.csv 에 적힌 것은 빼고,
이미 올린 파일은 uploaded.txt 를 보고 건너뛴다 (gcloud 로그인 사용).
--mark 는 uploaded.txt 의 파일에 canonical=true 표시만 붙인다.
끊겨도 같은 명령으로 이어서 하며, 있는 파일은 건너뛴다.
API 키는 환경변수 ELEVENLABS_API_KEY 또는 .env. ffmpeg 필요.

클립 하나마다 따로 합성한다. 여러 개를 묶어 읽혀서 자르지 않는다.
앞뒤 무음만 다듬는다.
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
import shutil
import socket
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
    "sujin": "PdwcibZFGlropGmH6jtM",  # JADU - Gentle & Expressive
    "christian": "HrAPO433QYkPmU4F4CHw",  # Jun Ho - Friendly & Drama Actor
    "maya": "bQlkYuipD5BHEhntA5iz",  # JY Trendy
    "hyuna": "y5f7HlwtZW6hFLxr7puu",  # Jin - Natural & Friendly
    "andrea": "HCCfthU951yGEv1opAki",  # Soyeon
    "lena": "nMMuB1GJKX8pVED6FALk",  # Haeun
    "daniel": "xsfFw9plbX0VhNMhHgl1",  # Apollo
    "minho": "pb3lVZVjdFWbkhPKlelB",  # Harry Kim
    "dongsun": "qNaZx6wRiQJf4VSKTneI",  # Mrs. Kim
    "byeongcheol": "FQ3MuLxZh0jHcZmA5vW1",  # Do Hyeon
    "jun": "vn80HZNY7EsdYzoFRYZm",  # SK - Friendly & Mid-High Pitch
}
# 여러 사람이 나오는 듣기 지문. 이름이 적힌 줄은 그 사람 목소리로, 나머지는
# 해설 목소리로 한 줄씩 합성해 순서대로 이어 붙인다. 이름표는 읽지 않는다.
NARRATOR = "Ke7lBQC9SLN4LTm3dcNO"  # Yona - Natural, Warm and Clear
SPEAKERS = {"female": (VOICES["female"], CAST["lena"]), "male": (VOICES["male"], CAST["jun"])}
GENDER = {**dict.fromkeys(("민서", "지수", "서연", "하린", "유나", "민지", "윤서"), "female"),
          **dict.fromkeys(("준호", "도윤", "지후", "도하", "현우", "지호"), "male")}
LABEL = re.compile(r"^(?:(?P<lead>[^:\n]{1,40}\.) )?(?P<who>[가-힣]+(?: [가-힣]+)?): (?P<line>.+)$")
PAUSE = .45
MODEL = "eleven_v4"
OUT = os.path.join(G.OUT, "_elevenlabs")
SHORT = 8  # 이 길이 이하는 stability 를 높여 또박또박 읽힌다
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


def vocab_texts(columns=("korean", "example_korean")):
    """{문장: 순서}. A1 부터 CSV 순서대로."""
    path = os.path.join(G.ROOT, "assets/data/korean_vocab.csv")
    with open(path, encoding="utf-8-sig", newline="") as fh:
        rows = sorted(csv.DictReader(fh), key=lambda row: row["level"])
    texts = {}
    for i, row in enumerate(rows):
        for column in columns:
            texts.setdefault((row.get(column) or "").strip(), i)
    return texts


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


def uploaded():
    """ElevenLabs 로 만들어 이미 올린 파일의 Storage 경로."""
    path = os.path.join(OUT, "uploaded.txt")
    if not os.path.exists(path):
        return set()
    with open(path, encoding="utf-8") as fh:
        return set(fh.read().split())


def old_pairs():
    """앱이 쓰는데 아직 예전 목소리인 것. 먼저 바꿀 것부터."""
    order = {}
    for i, level in enumerate(("a1", "a2", "b1", "b2", "c1", "c2")):
        lessons = [x for x in _load("listening_lessons.json")["lessons"] if x["level"] == level]
        for text in _strings([_load(f"scenarios_{level}.json"), lessons]):
            order.setdefault(text.strip(), (0, i))
    for i, item in enumerate(_load("cloze.json")["items"]):
        order.setdefault(item["fullKo"].strip(), (1, i))
    for text in hangul_texts():
        order[text] = (3, 0)
    done = uploaded()
    return sorted((p for p in G.runtime_pairs() if G.cache_relative_path(*p) not in done),
                  key=lambda p: (order.get(p[1], (2, 0)), p))


def course_pairs():
    """수업에서 듣는 문장. 음성 목록(receipt)에 아직 없는 것이 먼저 온다."""
    if G.ROOT not in sys.path:
        sys.path.insert(0, G.ROOT)
    from tool import build_course_audio_receipt as receipt
    listed = {row["cache_path"] for row in receipt.read_receipt()}
    letters = hangul_texts()
    paths = sorted(receipt.expected_pairs().items(), key=lambda p: (p[0] in listed, p[0]))
    return [(path.split("/")[2], text) for path, text in paths if text not in letters]


def site_pairs():
    """홈페이지에서 들려주는 글자와 문장. 첫 번째로 적힌 목소리로 녹음한다."""
    with open(os.path.join(G.ROOT, "hangul-sori-site-local/app/journey/voices.json"), encoding="utf-8") as fh:
        return [(voices[0], text) for text, voices in json.load(fh).items()]


def select(scope):
    cast = cast_pairs()
    if scope == "cast":
        return sorted(cast)
    if scope == "course":
        return course_pairs()
    if scope == "site":
        return site_pairs()
    if scope == "missing":
        stored = G.remote_cache_paths()
        return [p for p in G.runtime_pairs() if G.cache_relative_path(*p) not in stored]
    if scope == "old":
        return old_pairs()
    pairs = sorted(set(G.collect()))
    if scope in ("word", "example"):
        order = vocab_texts(("korean",) if scope == "word" else ("example_korean",))
        return sorted((p for p in pairs if p[1] in order), key=lambda p: (order[p[1]], p))
    if scope == "all":
        return sorted(cast | set(select("stable")) | set(select("rest")))
    keep = hangul_texts() | set(vocab_texts())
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


# 보기 문장 하나에 붙은 이름표. 화면에는 보이지만 소리로는 읽지 않는다.
SOLO = {"직원", "안내", "반 대표", "친한 친구에게", "친구에게", "조사 보고서"}


def spoken(text):
    match = LABEL.match(text)
    if match and match["who"] in SOLO:
        text = match["line"]
    return text if text[-1] in ".?!…~" else text + "."


def turns(text):
    """[(목소리 id, 읽을 말)]. 두 번 이상 이름표가 나오는 대화가 아니면 빈 목록."""
    lines = [line.strip() for line in text.split("\n") if line.strip()]
    found = [LABEL.match(line) for line in lines]
    if sum(map(bool, found)) < 2:
        return []
    voices, result, last = {}, [], "male"
    for line, match in zip(lines, found):
        if not match or match["who"] in ("내레이션", "해설"):
            result.append((NARRATOR, match["line"] if match else line))
            continue
        who = match["who"]
        if who not in voices:
            gender = GENDER.get(who) or ("male" if last == "female" else "female")
            pool = [v for v in SPEAKERS[gender] if v not in voices.values()]
            voices[who] = (pool or SPEAKERS[gender])[0]
            last = gender
        if match["lead"]:
            result.append((NARRATOR, match["lead"]))
        result.append((voices[who], match["line"]))
    return result


def cost(text):
    return sum(len(spoken(line)) for _, line in turns(text) or [("", text)])


def plan(pairs):
    """[(목소리 id, 문장, [저장할 pair, …])]. 클립마다 요청 하나."""
    letters = hangul_texts()
    jobs = {}
    for voice, text in pairs:
        if voice in CAST:
            vid = CAST[voice]
        else:  # 한글 글자는 여성·남성 키가 같은 목소리라 한 번만 합성한다
            vid = VOICES["female" if text in letters else voice]
        jobs.setdefault((vid, text), []).append((voice, text))
    return [(vid, text, items) for (vid, text), items in jobs.items()]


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
            # 주소를 못 찾은 요청은 서버에 닿지 않아 과금되지 않는다. 계속 기다려 본다.
            # 그 밖에 응답을 못 받은 요청은 과금됐을 수 있어 한 번만 다시 보낸다.
            offline = isinstance(getattr(error, "reason", None), socket.gaierror)
            if attempt and not offline:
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


def speech(levels, floor=-45):
    """소리가 있는 구간 (시작, 끝) 초. 없으면 None."""
    loud = [i for i, level in enumerate(levels) if level > floor]
    return (loud[0] / 100, (loud[-1] + 1) / 100) if loud else None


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


def join(parts, target):
    """따로 합성한 줄 [(파일, 시작, 끝, 평균 크기)] 을 쉼을 넣어 한 파일로 잇는다."""
    command, chain = ["ffmpeg", "-v", "error", "-y"], []
    for i, (source, start, end, level) in enumerate(parts):
        command += ["-i", source]
        pad = f",apad=pad_dur={PAUSE}" if i < len(parts) - 1 else ""
        chain.append(f"[{i}:a]atrim={start:.3f}:{end:.3f},asetpts=PTS-STARTPTS,"
                     f"volume={parts[0][3] - level:.2f}dB{pad}[p{i}]")
    graph = ";".join(chain) + ";" + "".join(f"[p{i}]" for i in range(len(parts)))
    subprocess.run(command + ["-filter_complex", f"{graph}concat=n={len(parts)}:v=0:a=1[out]",
                              "-map", "[out]", "-b:a", "128k", target], check=True)


class Runner:
    def __init__(self, key, limit, synth_fn=synth):
        self.key, self.limit, self.synth = key, limit, synth_fn
        self.used = self.saved = 0
        self.odd = []

    def run(self, vid, text, pairs):
        dialog = turns(text)
        if self.used + cost(text) > self.limit:
            raise Budget
        if dialog:
            self.run_dialog(dialog, text, pairs)
            return
        line = spoken(text)
        self.used += len(line)
        audio = self.synth(self.key, vid, line, len(text) <= SHORT)
        with tempfile.TemporaryDirectory() as tmp:
            source = os.path.join(tmp, "take.mp3")
            with open(source, "wb") as fh:
                fh.write(audio)
            levels = loudness(source)
            span = speech(levels)
            if not span:
                self.odd.append((text, "소리 없음"))
                return
            a, b = span
            syllables = len(re.findall("[가-힣]", text)) or 1
            if not .06 <= (b - a) / syllables <= .75:
                self.odd.append((text, round(b - a, 2)))
            for pair in pairs:
                write_clip(source, out_path(pair), max(0, a - .05),
                           min(len(levels) / 100, b + .12))
                self.saved += 1


    def run_dialog(self, dialog, text, pairs):
        with tempfile.TemporaryDirectory() as tmp:
            parts = []
            for i, (vid, line) in enumerate(dialog):
                line = spoken(line)
                self.used += len(line)
                source = os.path.join(tmp, f"{i}.mp3")
                with open(source, "wb") as fh:
                    fh.write(self.synth(self.key, vid, line, len(line) <= SHORT))
                levels = loudness(source)
                span = speech(levels)
                if not span:
                    self.odd.append((text, f"소리 없음: {line}"))
                    return
                loud = [level for level in levels if level > -45]
                parts.append((source, max(0, span[0] - .05), span[1] + .12, sum(loud) / len(loud)))
            whole = os.path.join(tmp, "dialog.mp3")
            join(parts, whole)
            for pair in pairs:
                os.makedirs(os.path.dirname(out_path(pair)), exist_ok=True)
                shutil.copyfile(whole, out_path(pair))
                self.saved += 1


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


def upload(pairs, runner=None):
    """합성해 둔 앱 키 클립을 Storage 에 올린다. (올린 수, 듣고 정할 수)"""
    report, log = (os.path.join(OUT, n) for n in ("check_these.csv", "uploaded.txt"))
    odd, done = set(), uploaded()
    if os.path.exists(report):
        with open(report, encoding="utf-8-sig", newline="") as fh:
            odd = {row[0] for row in csv.reader(fh) if row}
    ready = [p for p in pairs if os.path.exists(out_path(p))]
    held = [p for p in ready if p[1] in odd]
    items = []
    for pair in ready:
        key = G.cache_relative_path(*pair)
        if pair[1] not in odd and key not in done:
            items.append(G.UploadItem(out_path(pair), key, G.voice_folder(pair[0])))
    sent = 0
    for chunk in G.chunk_uploads(items):
        G.upload_chunks([chunk], runner=runner)
        with open(log, "a", encoding="utf-8") as fh:
            fh.writelines(item.relative_path + "\n" for item in chunk)
        sent += len(chunk)
        print(f"  업로드 {sent:,}/{len(items):,}")
    return sent, len(held)


def mark(runner=None):
    """이미 올린 파일에 canonical=true 를 붙인다. storage.rules 가 이 표시를 본다."""
    with open(os.path.join(OUT, "uploaded.txt"), encoding="utf-8") as fh:
        urls = [f"gs://{G.BUCKET}/{key}" for key in fh.read().split()]
    (runner or subprocess.run)(
        G.gcloud_argv("storage", "objects", "update", "--read-paths-from-stdin",
                      "--update-custom-metadata=canonical=true", "--project", G.PROJECT),
        input="\n".join(urls) + "\n", text=True, check=True)
    return len(urls)


def main(argv=None):
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description="ElevenLabs v4 로컬 합성")
    parser.add_argument("--scope", choices=("word", "example", "stable", "cast", "rest", "course", "missing", "old", "site", "all"), default="stable")
    parser.add_argument("--go", action="store_true", help="실제로 합성 (크레딧 사용)")
    parser.add_argument("--max-chars", type=int, help="이번에 쓸 최대 글자 수")
    parser.add_argument("--upload", action="store_true", help="합성해 둔 클립을 앱 Storage 에 올린다")
    parser.add_argument("--mark", action="store_true", help="이미 올린 파일에 canonical 표시를 붙인다")
    args = parser.parse_args(argv)
    if args.mark:
        print(f"표시 완료 {mark():,}개")
        return 0
    if args.go and args.upload:
        parser.error("--go 와 --upload 는 따로 실행합니다")
    if args.go and not args.max_chars:
        parser.error("--go 에는 --max-chars 가 필요합니다")

    selected = select(args.scope)
    if args.upload:
        sent, held = upload(selected)
        print(f"업로드 {sent:,}개 완료, 듣고 정할 것 {held:,}개는 올리지 않았습니다")
        return 0
    waiting = [p for p in selected if p[0] in CAST and not CAST[p[0]]]
    skip = set(waiting)
    selected = [p for p in selected if p not in skip]
    todo = [p for p in selected if not os.path.exists(out_path(p))]
    jobs = plan(todo)
    chars = sum(cost(text) for _, text, _ in jobs)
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
    if not shutil.which("ffmpeg"):  # 다듬지 못하면 크레딧만 쓰고 저장하지 못한다
        raise SystemExit("ffmpeg 를 찾을 수 없습니다. 크레딧은 쓰지 않았습니다.")
    runner = Runner(key, args.max_chars)
    try:
        for i, job in enumerate(jobs, 1):
            runner.run(*job)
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
