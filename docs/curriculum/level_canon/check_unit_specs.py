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
from build_unit_vocab_allocation import vocabulary_rows

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "tool"))
from build_course_levels import bare_form, unit_forms

ORDER = ["1-1", "1-2", "2-1", "2-2", "3-1", "3-2", "4-1", "4-2", "5-1", "5-2", "6-1", "6-2"]

with (HERE / "grammar_allocation.csv").open(encoding="utf-8-sig", newline="") as stream:
    ALLOC = list(csv.DictReader(stream))

# Keep the published sense number. Only unnumbered curriculum notation can match a family.
exact_levels: dict[str, set[str]] = {}
family_levels: dict[str, set[str]] = {}
for row in ALLOC:
    for form in [row["form"], *filter(None, (v.strip() for v in row["variants"].split(",")))]:
        exact_levels.setdefault(form, set()).add(row["level_id"])
        family_levels.setdefault(bare_form(form), set()).add(row["level_id"])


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


def main() -> int:
    only = set(sys.argv[1:])
    bad = 0
    try:
        vocab_rows = list(vocabulary_rows(only or None))
    except ValueError as error:
        print(error)
        return 1
    used_funcs: set[str] = set()
    used_topics: set[str] = set()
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
        level_vocab = [r for r in vocab_rows if r["unit_id"].startswith(lid + ".")]
        info = [r["word"] for r in level_vocab if not r["selected_grade"]]
        exc = [r["word"] for r in level_vocab if r["exception"]]
        for line in spec.splitlines():
            if line.startswith("### "):
                unit = line[4:].split()[0]
            elif line.startswith("- 표준:"):
                tm = re.search(r"주제\[([^\]]+)\] · 기능\[([^\]]+)\] · 텍스트\[([^\]]+)\]$", line)
                if not tm:
                    bad += 1
                    print(f"{lid} {unit} 표준 줄 형식 오류")
                    continue
                for t in re.split(r"·(?![^(]*\))", tm.group(1)):
                    t = re.sub(r"\(.*?\)", "", t).strip()
                    used_topics.add(t)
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
                for f in sorted(unit_forms(line.split(":", 1)[1])):
                    choices = exact_levels.get(f, set()) if f != bare_form(f) else family_levels.get(f, set())
                    if not choices:
                        if f != bare_form(f) and bare_form(f) in family_levels:
                            bad += 1
                            print(f"{lid} {unit} 등록되지 않은 문법 뜻 번호: {f}")
                        else:
                            print(f"{lid} {unit} chunk(336 밖): {f}")
                    elif all(ORDER.index(lv) > ORDER.index(level) for lv in choices):
                        bad += 1
                        print(f"{lid} {unit} GRAMMAR {f} = {sorted(choices)} > {level}")
        if exc:
            print(f"{lid} 정본 예외(*) {len(exc)}: {', '.join(exc)}")
        if info:
            print(f"{lid} 용례 급수 미확인 {len(info)}: {', '.join(sorted(set(info)))}")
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
                used |= unit_forms(line.split(":", 1)[1])
        missing = [r["form"] for r in ALLOC if r["level_id"] == level
                   and r["form"] not in used and bare_form(r["form"]) not in used]
        if missing:
            bad += len(missing)
            print(f"{path.stem.split('_')[0]} 단원에 안 붙은 문법 {len(missing)}: {', '.join(missing)}")
    # function coverage over the whole course (52 standard functions)
    if not only:
        missing_topics = sorted(set(TOPICS) - used_topics)
        bad += len(missing_topics)
        print(f"표준 주제 {len(TOPICS)}개 중 단원에 안 쓰인 것 {len(missing_topics)}: {', '.join(missing_topics)}")
        std_items = [i.strip() for row in re.findall(r"^\| F\d [^|]+ \| ([^|]+) \|$", STD, re.M) for i in row.split(",")]
        flat = " ".join(used_funcs)
        missing = [i for i in std_items if i.replace(" 표현하기", "").replace("하기", "").split("/")[0] not in flat]
        bad += len(missing)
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
