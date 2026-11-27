"""Check the per-unit specs ("## 단원 명세") of every level file against the canon.

Rules
  핵심 어휘  : every NIKL headword must have grade <= the level's grade.
  확장 어휘  : grade <= level grade + 1 (receptive), else violation.
  문법       : every form must exist in grammar_allocation.csv with level <= this level
               (forms not in the 336 list are reported as 'chunk' for review).
Words not in the NIKL list (loanwords, names, compounds) are listed as info.
A word written with a trailing * is a canon exception (survival need above its grade);
it is not a violation but every level prints its exception list, and the level file
must give the reason in its 예외 line.
N+하다 verbs are looked up by their noun (공부하다 -> 공부).

Run: python docs/curriculum/level_canon/check_unit_specs.py [L01 ...]
"""
from __future__ import annotations

import csv
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
ORDER = ["1-1", "1-2", "2-1", "2-2", "3-1", "3-2", "4-1", "4-2", "5-1", "5-2", "6-1", "6-2"]

vgrade: dict[str, int] = {}
for r in csv.DictReader((ROOT / "tools/content_factory/lexicon/nikl_kiiq_2017_vocab.csv").open(encoding="utf-8")):
    vgrade[r["headword"]] = min(vgrade.get(r["headword"], 9), int(r["grade"]))
galloc: dict[str, str] = {}
ALLOC = list(csv.DictReader((HERE / "grammar_allocation.csv").open(encoding="utf-8")))
for r in csv.DictReader((HERE / "grammar_allocation.csv").open(encoding="utf-8")):
    for f in [r["form"]] + [v.strip() for v in r["variants"].split(",") if v.strip()]:
        key = re.sub(r"\d+(\(\d\))?$", "", re.sub(r"\((?!\d\))[^)]*\)", "", f)).strip()
        if key not in galloc or ORDER.index(r["level_id"]) < ORDER.index(galloc[key]):
            galloc[key] = r["level_id"]


def words(line: str) -> list[str]:
    body = line.split(":", 1)[1]
    body = re.sub(r"\([^)]*\)", "", body)
    return [w.strip() for w in re.split(r"[,·/]", body) if w.strip()]


def main() -> int:
    only = set(sys.argv[1:])
    bad = 0
    for path in sorted(HERE.glob("L*_*.md")):
        lid = path.stem.split("_")[0]
        if only and lid not in only:
            continue
        level = path.stem.split("_", 1)[1]
        grade = 0 if level == "intro" else int(level[0])
        text = path.read_text(encoding="utf-8")
        if "## 단원 명세" not in text:
            print(f"{lid}: 단원 명세 없음")
            continue
        spec = text.split("## 단원 명세", 1)[1]
        unit = "?"
        info: list[str] = []
        exc: list[str] = []
        for line in spec.splitlines():
            if line.startswith("### "):
                unit = line[4:].split()[0]
            elif line.startswith("- 핵심 어휘:") or line.startswith("- 확장 어휘:"):
                limit = grade if "핵심" in line else grade + 1
                for w in words(line):
                    if w.endswith("*"):
                        exc.append(w[:-1])
                        continue
                    g = vgrade.get(w)
                    if g is None and w.endswith("하다") and len(w) > 2:
                        g = vgrade.get(w[:-2])
                    if g is None:
                        info.append(w)
                    elif grade and g > limit:
                        bad += 1
                        print(f"{lid} {unit} VOCAB {w} = {g}급 > 허용 {limit}급 ({line[2:7]})")
            elif line.startswith("- 문법:") and grade:
                for f in words(line):
                    key = re.sub(r"\d+$", "", f)
                    lv = galloc.get(key)
                    if lv is None:
                        print(f"{lid} {unit} chunk(336 밖): {f}")
                    elif ORDER.index(lv) > ORDER.index(level):
                        bad += 1
                        print(f"{lid} {unit} GRAMMAR {f} = {lv} > {level}")
        if exc:
            print(f"{lid} 정본 예외(*) {len(exc)}: {', '.join(exc)}")
        if info:
            print(f"{lid} NIKL 밖 단어 {len(info)}: {', '.join(sorted(set(info)))}")
    # coverage: every allocated grammar item must appear in some unit 문법 line of its level
    for path in sorted(HERE.glob("L*_*.md")):
        level = path.stem.split("_", 1)[1]
        if level == "intro" or (only and path.stem.split("_")[0] not in only):
            continue
        text = path.read_text(encoding="utf-8")
        if "## 단원 명세" not in text:
            continue
        used = set()
        for line in text.split("## 단원 명세", 1)[1].splitlines():
            if line.startswith("- 문법:"):
                used |= {re.sub(r"\d+$", "", w) for w in words(line)}
        missing = [r["form"] for r in ALLOC if r["level_id"] == level
                   and re.sub(r"\d+(\(\d\))?$", "", re.sub(r"\((?!\d\))[^)]*\)", "", r["form"])).strip() not in used]
        if missing:
            print(f"{path.stem.split('_')[0]} 단원에 안 붙은 문법 {len(missing)}: {', '.join(missing)}")
    print("violations:", bad)
    return 1 if bad else 0


if __name__ == "__main__":
    raise SystemExit(main())
