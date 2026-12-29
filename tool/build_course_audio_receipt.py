#!/usr/bin/env python3
"""Refresh docs/curriculum/level_canon/course_audio_files.csv from Storage.

The receipt lists every course-study utterance (lesson syllables and
sentences, practice word cards, intro roleplay and scenario cues) with the
exact Firebase Storage object that plays it. A row is kept while Storage still
serves the generation it names; new and re-recorded utterances are downloaded
once and decoded to measure their length. Utterances no longer taught are
dropped. --check compares the utterances only and needs no login.

Needs the same login as tool/generate_tts.py (gcloud auth login) and the
audio already uploaded (`python tool/generate_tts.py --missing-from-storage`).

    python tool/build_course_audio_receipt.py           # write the receipt
    python tool/build_course_audio_receipt.py --check   # exit 1 if stale
"""
import argparse
import base64
import csv
import hashlib
import io
import json
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from tool import build_course_practice_units as practice  # noqa: E402
from tool import generate_tts  # noqa: E402

RECEIPT = ROOT / "docs/curriculum/level_canon/course_audio_files.csv"
FIELDS = ["cache_path", "korean", "source", "gcs_generation", "bytes",
          "md5_base64", "decoded_seconds"]
NEW_SOURCE = "receipt-refresh"


def expected_pairs():
    """The (voice, text) set that tool/test_build_course_practice_units.py
    requires, computed the same way."""
    catalog = practice.read_json(practice.OUTPUT)
    intro = practice.read_json(practice.DATA / "hangul_l00.json")
    syllable = intro["introduction"]["firstSyllable"]
    pairs = set(generate_tts.collect_course_study_pairs(catalog, syllable))
    words = practice.read_json(practice.DATA / "course_practice_words.json")
    for cards in words.values():
        for card in cards:
            pairs.add((card.get("voice") or generate_tts.auto_voice(card["ko"]), card["ko"]))
    for _, line in generate_tts.course_conversation_audio(
        practice.read_json(practice.DATA / "course_intro_roleplay.json"),
        practice.read_json(practice.DATA / "course_scenario_cues.json"),
    ):
        pairs.add((line["voice"], line["textKo"]))
    return {generate_tts.cache_relative_path(v, t): t for v, t in pairs}


def read_receipt():
    if not RECEIPT.exists():
        return []
    with RECEIPT.open(encoding="utf-8-sig", newline="") as fh:
        return list(csv.DictReader(fh))


def gcloud_json(*args):
    out = subprocess.run(generate_tts.gcloud_argv(*args), capture_output=True,
                         check=True)
    return json.loads(out.stdout.decode("utf-8") or "[]")


def storage_metadata():
    """{cache path: generation and md5_hash} of every stored clip, in one call."""
    prefix = f"gs://{generate_tts.BUCKET}/tts/{generate_tts.TTS_CACHE_REVISION}/**"
    listing = gcloud_json("storage", "objects", "list", prefix,
                          "--format=json(name,generation,md5_hash)")
    return {info["name"]: info for info in listing}


def download(paths, folder):
    """One batched copy; files land as <folder>/<sha>.mp3."""
    urls = "\n".join(f"gs://{generate_tts.BUCKET}/{p}" for p in sorted(paths))
    subprocess.run(generate_tts.gcloud_argv("storage", "cp", "-I", str(folder)),
                   input=urls.encode("utf-8"), check=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()

    expected = expected_pairs()
    current = read_receipt()
    kept = [r for r in current if expected.get(r["cache_path"]) == r["korean"]]
    have = {r["cache_path"] for r in kept}
    missing = sorted(p for p in expected if p not in have)
    dropped = len(current) - len(kept)
    print(f"expected {len(expected)}, kept {len(kept)}, new {len(missing)}, dropped {dropped}")
    if args.check:
        sys.exit(1 if (missing or dropped) else 0)
    meta = storage_metadata()
    absent = sorted(p for p in expected if p not in meta)
    if absent:
        for path in absent:
            print(f"  not in Storage: {path}  {expected[path]}")
        raise SystemExit(f"{len(absent)} utterances have no audio yet; receipt not written")
    current_rows = [r for r in kept
                    if str(meta[r["cache_path"]]["generation"]) == r["gcs_generation"]]
    print(f"re-recorded {len(kept) - len(current_rows)}")
    missing = sorted(set(expected) - {r["cache_path"] for r in current_rows})
    if not missing and not dropped:
        print("receipt is current")
        return

    rows = list(current_rows)
    if missing:
        with tempfile.TemporaryDirectory() as tmp:
            download(missing, tmp)
            for path in missing:
                data = (Path(tmp) / Path(path).name).read_bytes()
                info = meta[path]
                md5 = base64.b64encode(hashlib.md5(data).digest()).decode()
                remote_md5 = info.get("md5_hash") or info.get("md5Hash")
                if remote_md5 and remote_md5 != md5:
                    raise SystemExit(f"MD5 mismatch for {path}")
                seconds = generate_tts.mp3_duration(data)
                if not seconds or seconds <= 0:
                    raise SystemExit(f"could not decode {path}")
                rows.append({
                    "cache_path": path,
                    "korean": expected[path],
                    "source": NEW_SOURCE,
                    "gcs_generation": str(info.get("generation", "")),
                    "bytes": str(len(data)),
                    "md5_base64": md5,
                    "decoded_seconds": f"{seconds:.2f}",
                })
    rows.sort(key=lambda r: r["cache_path"])
    buf = io.StringIO()
    writer = csv.DictWriter(buf, fieldnames=FIELDS, lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    RECEIPT.write_text(buf.getvalue(), encoding="utf-8", newline="\n")
    print(f"wrote {len(rows)} rows to {RECEIPT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
