"""Build the 13-step grammar allocation (NIKL 336 -> 한글소리 level_id).

Source of truth for *which grade* an item belongs to:
  tools/content_factory/lexicon/nikl_kiiq_2017_grammar.csv  (국제 통용 한국어 표준 교육과정 2017)
This script only decides the *half* (n-1 vs n-2) inside a grade. A grade is
never changed here: 1급 items stay in 1-1/1-2, 2급 in 2-1/2-2, and so on.

Half placement basis, in priority order:
  sejong:<book> u<unit>  - the item is a 목표 문법 of that unit in
                            세종한국어 회화 익힘책 (1~4) or 세종학당 한국어 5B/6B
                            (docs/data/sejong/syllabus_sejong*.json)
  sejong:5A/6A u<unit>   - read from the 교재 구성표 of 세종학당 한국어 5A/6A
                            (scanned PDF, rendered and read 2026-11-28)
  judgement               - linguistic sequencing: functional need of the
                            half's Can-do, form dependency, frequency

Run:  python docs/curriculum/level_canon/build_grammar_allocation.py
Writes grammar_allocation.csv next to this file and fails loudly if a listed
form does not exist in the NIKL csv.
"""
from __future__ import annotations

import csv
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
SRC = ROOT / "tools/content_factory/lexicon/nikl_kiiq_2017_grammar.csv"
OUT = HERE / "grammar_allocation.csv"

# Forms placed in the FIRST half of each grade, with basis.
# Every other item of that grade goes to the second half (basis in SECOND).
FIRST: dict[str, dict[str, str]] = {
    "1": {  # 1-1: 명사문·현재 해요체·기본 조사·존재·위치·요청
        "이다": "sejong:1-1 u1", "이 아니다": "sejong:1-1 u3", "은1": "sejong:1-1 u1",
        "이": "sejong:1-1 u3", "을1": "sejong:1-1 u6", "에": "sejong:1-1 u2,u4,u7",
        "의": "sejong:1-1 u4", "하고": "sejong:1-1 u5", "도": "judgement: 첨가 '저도요' 즉시 필요",
        "만": "judgement", "에서": "judgement: 장소+행동 (세종 1-2 u8, 앞당김)",
        "부터": "judgement: 날짜·시간 단원", "까지": "judgement: 날짜·시간 단원",
        "-어2": "sejong:1-1 u2 (해요체)", "-으세요": "sejong:1-1 u7",
    },
    "2": {  # 2-1: 생활 과업(권유·안부·길·주문·일과·전화)
        "이나": "sejong:2-1 u1", "-으면": "sejong:2-1 u7", "-을래": "sejong:2-1 u4",
        "-거나": "judgement", "-게2": "judgement: 맛·상태 부사형", "-으면서": "judgement",
        "마다": "judgement: 일과·빈도", "밖에": "judgement: 주문·수량", "처럼": "judgement",
        "께": "judgement: 안부·선물", "에게서": "judgement", "한테서": "judgement",
        "에게로": "judgement", "-어 주다": "judgement: 예약·부탁 (2-1 u7 '예약해 주세요')",
        "-는 동안에": "judgement: 일과", "-기 때문에": "judgement: 이유 확장",
        "-지": "judgement: 확인 '-지요'", "-게 되다": "judgement", "-기로 하다": "judgement",
        "-어도 되다": "judgement: 허락 묻기", "에다가": "judgement",
        "-다가1(1)": "judgement: 전환 '가다가'",
    },
    "3": {  # 3-1: 관계 조정(계획·여가·약속 변경·집안일·경험·교환·신청)
        "-어야": "judgement", "-느라고": "judgement: 늦은 이유 해명",
        "-어도": "sejong:3-1 u6 (-아도 되다 확장)", "-으려면": "judgement",
        "-자마자": "judgement", "-었더니": "judgement", "같이": "judgement",
        "대로": "judgement", "만큼": "judgement", "보고": "judgement: 구어 대상",
        "아1": "sejong:3-1 u4 (반말 호격)", "요1": "judgement: 반말↔해요 전환",
        "이고": "judgement", "-는다": "judgement: 반말·해라체 도입", "-니2": "judgement",
        "-자3": "sejong:3-1 u4 (반말 청유)", "-잖아": "judgement",
        "-고 나다": "sejong:3-1 u2", "-고 싶어 하다": "judgement",
        "-기 위해": "judgement", "-기는": "sejong:3-1 u7", "-는 대신에": "judgement",
        "-는 중이다": "judgement", "-어 가다": "judgement", "-어 오다": "judgement",
        "-어 놓다": "judgement", "-어 두다": "judgement", "-어 드리다": "judgement",
        "-으면 안 되다": "judgement", "-으면 좋겠다": "sejong:3-1 u7",
        "-은 다음에": "judgement", "에 대하여": "judgement",
        "-으려다가": "judgement", "-어야지1": "judgement",
    },
    "4": {  # 4-1: 원인·결과·성격·감정·습관·전달
        "-는 바람에": "sejong:4-1 u5", "-더니": "judgement: 관찰 후 변화",
        "-다시피": "judgement", "-더라도": "judgement", "-듯이": "judgement",
        "-을수록": "judgement", "-고서": "judgement", "-기에": "judgement: 이유",
        "-는다면1": "judgement", "-는지": "judgement",
        "-던데1": "judgement: 회상 근거 (세종 4-2 u9 -던데요 앞당김)",
        "까지2": "judgement", "마저": "judgement", "이라도": "judgement",
        "이나마": "judgement", "이야": "judgement", "-는다니2": "judgement",
        "-는다면서1": "judgement: 들은 말 확인", "-더라": "judgement", "-더군": "judgement",
        "-을걸": "judgement", "-어라1": "judgement: 해라체 명령",
        "-는 김에": "judgement", "-는 대로": "judgement", "-는 사이에": "judgement",
        "-는 줄": "judgement", "-는 탓에": "judgement", "-는 통에": "judgement",
        "-어 버리다": "sejong:4-1 u6 ('돼 버렸어')", "-어서인지": "judgement",
        "-을 뻔하다": "sejong:3-2 u10 이나 정본 4급이므로 4-1", "-고 해서": "judgement",
        "-고 보다": "judgement", "-나 싶다": "judgement",
    },
    "5": {  # 5-1: 구체→추상(직업·교육·건강·예술·행복 평가)
        "-는다는 것이": "sejong:5A u3", "-기 나름이다": "sejong:5A u2", "-는 법이다": "sejong:5A u9",
        "는 말할 것도 없고": "sejong:5A u7",
        "-게 마련이다": "judgement", "-기에 따라": "judgement", "-기가 쉽다": "judgement",
        "-기만 하다": "judgement", "-기에 앞서(서)": "judgement",
        "-는 동시에": "judgement", "-는 듯하다": "judgement", "-는 이상": "judgement",
        "-은 나머지": "judgement", "-은 채로": "judgement", "-을 만하다": "judgement",
        "-을 법하다": "judgement", "-었던": "judgement", "-어 내다": "judgement",
        "에 관하여": "judgement", "를 가지고": "judgement", "-길래": "judgement",
        "-고는": "judgement", "-을지라도": "judgement", "따라": "judgement",
        "조차": "judgement", "-더라고": "judgement: 경험 전달 (세종 3-2 u13 해요형은 수용만)",
        "-데": "judgement", "-는걸": "judgement", "-고말고": "judgement",
    },
    "6": {  # 6-1: 분석·요약·근거(현대 문어 논증)
        "-는 한이 있어도": "sejong:6A u3", "-을 바에": "sejong:6A u2", "-건대": "judgement",
        "-으리라": "sejong:6A u9 (-으리라 여겨지던)",
        "-건만": "judgement", "-기로서니": "judgement", "-느니만큼": "judgement",
        "-되": "sejong:6A u4", "-은들": "judgement",
        "-이라야": "judgement", "-자면1": "judgement", "-자면2": "judgement",
        "-기 일쑤이다": "judgement", "-기 짝이 없다": "judgement",
        "-는다는": "judgement", "-는다던가1": "judgement",
        "-어 치우다": "judgement", "-으려도": "judgement", "는 마당에": "judgement",
        "를 막론하고": "judgement", "이라고는": "judgement", "이라면": "judgement",
        "깨나": "judgement", "-을라치면": "judgement",
    },
}

SECOND = {
    "1": "sejong:1-2 u8~14 또는 judgement: 과거·계획·높임·이유·약속",
    "2": "sejong:2-2 u8~14 또는 judgement: 경험·초대·수식·예절·경과·문제 해결",
    "3": "sejong:3-2 u8~14 또는 judgement: 조언·절차·증상·전달·편이",
    "4": "sejong:4-2 u8~14 또는 judgement: 사회·직업·재난·제품·기술",
    "5": "sejong:5B 또는 judgement: 비교·관점·장르 담화",
    "6": "sejong:6B 또는 judgement: 정의·분류·반론·문학·전통 문체",
}

LEVEL = {"1": ("1-1", "1-2"), "2": ("2-1", "2-2"), "3": ("3-1", "3-2"),
         "4": ("4-1", "4-2"), "5": ("5-1", "5-2"), "6": ("6-1", "6-2")}
ORDER = ["1-1", "1-2", "2-1", "2-2", "3-1", "3-2", "4-1", "4-2", "5-1", "5-2", "6-1", "6-2"]


def main() -> None:
    rows = list(csv.DictReader(SRC.open(encoding="utf-8")))
    assert len(rows) == 336, len(rows)
    used: dict[str, set[str]] = {g: set() for g in FIRST}
    out = []
    for r in rows:
        g, form = r["grade"], r["form"]
        if form in FIRST[g]:
            level, basis = LEVEL[g][0], FIRST[g][form]
            used[g].add(form)
        else:
            level, basis = LEVEL[g][1], SECOND[g]
        out.append({"level_id": level, "nikl_grade": g, "category": r["category"],
                    "form": form, "variants": r["variants"], "basis": basis})
    for g, names in FIRST.items():
        missing = set(names) - used[g]
        assert not missing, f"grade {g}: FIRST forms not in NIKL csv: {missing}"
    out.sort(key=lambda x: ORDER.index(x["level_id"]))
    with OUT.open("w", encoding="utf-8", newline="\n") as f:
        w = csv.DictWriter(f, fieldnames=list(out[0]), lineterminator="\n")
        w.writeheader()
        w.writerows(out)
    print(dict(sorted(Counter(x["level_id"] for x in out).items(), key=lambda kv: ORDER.index(kv[0]))))
    inject_tables(out)


START, END = "<!-- grammar:start -->", "<!-- grammar:end -->"


def inject_tables(out: list[dict[str, str]]) -> None:
    """Fill the generated grammar table between the markers of each level file."""
    for i, level in enumerate(ORDER, start=1):
        path = HERE / f"L{i:02d}_{level}.md"
        rows = [r for r in out if r["level_id"] == level]
        lines = [START,
                 f"**국립국어원 {rows[0]['nikl_grade']}급 문법 중 이 반단계 배정: {len(rows)}개** "
                 "(자동 생성 — `build_grammar_allocation.py`에서 고친다)",
                 "",
                 "| 형태 | 범주 | 변이형 | 배정 근거 |",
                 "|---|---|---|---|"]
        lines += [f"| {r['form']} | {r['category']} | {r['variants']} | {r['basis']} |" for r in rows]
        lines.append(END)
        text = path.read_text(encoding="utf-8")
        head, rest = text.split(START, 1)
        _, tail = rest.split(END, 1)
        path.write_text(head + "\n".join(lines) + tail, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
