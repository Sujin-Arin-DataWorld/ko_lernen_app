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

from check_intro_specs import validate as validate_intro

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


STD = (HERE / "STANDARD_CURRICULUM.md").read_text(encoding="utf-8")
TOPICS = [t for t in re.findall(r"^\| ([^|]+?) \| [^|]+ \|$", STD.split("## 2.", 1)[1].split("## 3.", 1)[0], re.M)
          if t not in ("범주",) and not t.startswith("-")]
FUNCS: set[str] = set()
for row in re.findall(r"^\| F\d [^|]+ \| ([^|]+) \|$", STD, re.M):
    for item in row.split(","):
        item = item.strip()
        base = item.replace(" 표현하기", "")
        for part in base.split("/"):
            FUNCS.add(part.strip().replace("하기", "") )
        FUNCS.add(item)


def func_ok(name: str) -> bool:
    inner = re.findall(r"\(([^)]*)\)", name)
    cands = [re.sub(r"\(.*?\)", "", name)] + [c for i in inner for c in re.split(r"[·,]", i)]
    for c in cands:
        c = c.strip()
        key = c.replace(" 표현하기", "").replace("하기", "")
        if c in FUNCS or key in FUNCS or any(key and key in f for f in FUNCS):
            return True
    return False


def words(line: str) -> list[str]:
    body = line.split(":", 1)[1]
    body = re.sub(r"\([^)]*\)", "", body)
    return [w.strip() for w in re.split(r"[,·/]", body) if w.strip()]


def main() -> int:
    only = set(sys.argv[1:])
    bad = 0
    used_funcs: set[str] = set()
    for path in sorted(HERE.glob("L*_*.md")):
        lid = path.stem.split("_")[0]
        if only and lid not in only:
            continue
        level = path.stem.split("_", 1)[1]
        grade = 0 if level == "intro" else int(level[0])
        text = path.read_text(encoding="utf-8")
        if lid == "L00":
            try:
                intro_errors = validate_intro(text)
            except ValueError as error:
                intro_errors = [str(error)]
            for error in intro_errors:
                print(f"{lid}: {error}")
            bad += len(intro_errors)
            if not intro_errors:
                print(f"{lid}: 40 required jamo and nine unseen transfer examples verified")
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
            elif line.startswith("- 표준:"):
                tm = re.search(r"주제\[(.*?)\] · 기능\[(.*?)\]", line)
                if not tm:
                    bad += 1
                    print(f"{lid} {unit} 표준 줄 형식 오류")
                    continue
                for t in re.split(r"·(?![^(]*\))", tm.group(1)):
                    t = re.sub(r"\(.*?\)", "", t).strip()
                    if t not in TOPICS:
                        bad += 1
                        print(f"{lid} {unit} 표준 주제 아님: {t}")
                for fn in re.split(r",(?![^(]*\))", tm.group(2)):
                    fn = fn.strip()
                    used_funcs.add(fn)
                    if not func_ok(fn):
                        bad += 1
                        print(f"{lid} {unit} 표준 기능 아님: {fn}")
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
    # function coverage over the whole course (52 standard functions)
    if not only:
        std_items = [i.strip() for row in re.findall(r"^\| F\d [^|]+ \| ([^|]+) \|$", STD, re.M) for i in row.split(",")]
        flat = " ".join(used_funcs)
        missing = [i for i in std_items if i.replace(" 표현하기", "").replace("하기", "").split("/")[0] not in flat]
        print(f"표준 기능 {len(std_items)}개 중 단원에 안 쓰인 것 {len(missing)}: {', '.join(missing)}")
    # 2020 고시 성취기준 120개가 모두 자기 급의 실제 단원에 대응되는지
    if not only:
        import json
        std = json.loads((HERE / "standard_2020_achievement.json").read_text(encoding="utf-8"))
        amap = (HERE / "ACHIEVEMENT_MAP.md").read_text(encoding="utf-8")
        units = set()
        for path in HERE.glob("L*_*.md"):
            lid = path.stem.split("_")[0]
            t = path.read_text(encoding="utf-8")
            if "## 단원 명세" in t:
                units |= {f"{lid}.{u}" for u in re.findall(r"^### (U\d\d) ", t.split("## 단원 명세", 1)[1], re.M)}
        mapped = 0
        for k in "LSRW":
            for g in "123456":
                for i in range(1, 6):
                    m = re.search(rf"^\| {k}{g}-{i} \|.*\| ([^|]*) \|$", amap, re.M)
                    refs = [r.strip() for r in m.group(1).split(",")] if m else []
                    ok_lv = {f"L{2*int(g)-1:02d}", f"L{2*int(g):02d}"}
                    if not refs or any(r not in units or r.split(".")[0] not in ok_lv for r in refs):
                        bad += 1
                        print(f"성취기준 {k}{g}-{i} 대응 오류: {refs}")
                    else:
                        mapped += 1
        print(f"2020 고시 성취기준 대응: {mapped}/120")
    print("violations:", bad)
    return 1 if bad else 0


if __name__ == "__main__":
    raise SystemExit(main())
