"""Build ACHIEVEMENT_MAP.md: every 2020 고시 성취기준 (4 skills x 6 grades x 5) -> units.

Source: standard_2020_achievement.json, extracted from 「한국어 표준 교육과정」
(문화체육관광부고시 제2020-54호, 2020.11.27., 별책1, 공공누리 제1유형).
Code: L=듣기 S=말하기 R=읽기 W=쓰기, then grade, then item number (1 주제, 2 맥락,
3 기술·전략, 4 텍스트, 5 언어지식).  MAP is the Hangeulsori judgement of where
each standard is practised; check_unit_specs.py verifies every code is mapped
to existing units of its own grade.
"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STD = json.loads((HERE / "standard_2020_achievement.json").read_text(encoding="utf-8"))
SKILL = {"L": "듣기", "S": "말하기", "R": "읽기", "W": "쓰기"}
ELEM = ["주제", "맥락", "기술·전략", "텍스트", "언어지식"]

MAP = {
 "L1": ["L01.U03 L01.U05 L01.U08 L02.U01", "L01.U01 L01.U04 L02.U03", "L01.U06 L01.U09 L02.U05", "L01.U01 L01.U07 L01.U10", "L01.U02 L02.U08"],
 "S1": ["L01.U01 L01.U02 L01.U05", "L01.U03 L01.U08 L02.U04", "L01.U06 L01.U09 L02.U05", "L01.U07 L01.U10 L02.U04", "L01.U01 L02.U02"],
 "R1": ["L01.U08 L02.U06", "L02.U07", "L01.U06 L01.U09", "L01.U04 L01.U05 L02.U08", "L01.U02 L01.U03"],
 "W1": ["L01.U01 L02.U01", "L02.U07", "L01.U08 L02.U02", "L02.U04 L02.U05", "L01.U02"],
 "L2": ["L03.U02 L04.U05", "L03.U04 L03.U07 L04.U06", "L03.U03 L04.U04", "L03.U07 L04.U04", "L03.U06 L04.U07"],
 "S2": ["L03.U02 L04.U03", "L03.U04 L03.U07 L04.U06", "L03.U01 L04.U02", "L03.U05 L04.U01", "L03.U03 L04.U07"],
 "R2": ["L04.U01 L04.U05", "L03.U07 L04.U04", "L03.U03 L03.U04", "L04.U04 L04.U07", "L03.U05"],
 "W2": ["L03.U05 L04.U01", "L03.U02 L04.U02", "L04.U05", "L03.U05 L04.U03", "L03.U01"],
 "L3": ["L05.U01 L06.U06", "L05.U06 L06.U05", "L06.U01 L06.U07", "L05.U03 L06.U04", "L05.U05 L06.U02"],
 "S3": ["L05.U01 L06.U06", "L05.U03 L05.U06", "L05.U05 L06.U03", "L05.U07 L06.U02", "L06.U07"],
 "R3": ["L06.U03 L06.U06", "L05.U06 L06.U04", "L06.U06", "L05.U07 L06.U02", "L05.U02"],
 "W3": ["L06.U03", "L05.U06 L05.U07", "L06.U06 L06.U07", "L05.U04 L06.U02", "L05.U05"],
 "L4": ["L08.U01 L08.U02", "L08.U04", "L07.U05 L08.U03", "L07.U07 L08.U03", "L07.U03 L08.U06"],
 "S4": ["L08.U02", "L08.U04", "L07.U05", "L08.U04 L08.U07", "L07.U01"],
 "R4": ["L08.U01 L08.U06", "L08.U02 L08.U05", "L07.U02", "L07.U03 L08.U06", "L08.U06"],
 "W4": ["L08.U01", "L08.U05", "L07.U05", "L08.U01 L08.U06", "L08.U06"],
 "L5": ["L09.U01 L10.U02", "L09.U04", "L09.U02 L09.U04", "L09.U07 L10.U02 L10.U10", "L09.U02"],
 "S5": ["L09.U01 L10.U03", "L09.U02 L09.U04", "L09.U09 L10.U06", "L09.U02 L10.U09", "L09.U02"],
 "R5": ["L09.U05 L10.U02", "L09.U04", "L09.U03", "L09.U03 L10.U07", "L09.U05 L10.U08"],
 "W5": ["L10.U02", "L09.U02", "L10.U07", "L10.U02 L10.U09", "L09.U10 L10.U03"],
 "L6": ["L11.U04 L11.U09", "L12.U04", "L11.U05 L12.U07", "L11.U02 L11.U09 L12.U01", "L12.U11"],
 "S6": ["L11.U04", "L12.U04", "L11.U01 L11.U03", "L11.U09 L11.U10", "L12.U10"],
 "R6": ["L12.U01 L12.U02", "L12.U07", "L11.U07 L12.U03", "L12.U09 L12.U10", "L12.U09 L12.U11"],
 "W6": ["L12.U02", "L12.U05", "L12.U08", "L11.U06 L12.U10", "L12.U10"],
}


def main() -> None:
    lines = ["# 표준 성취기준(2020 고시) ↔ 한글소리 단원 대응표", "",
             "> 자동 생성: `python build_achievement_map.py`. 원문: 「한국어 표준 교육과정」(문화체육관광부고시 제2020-54호) 표 3~6. 대응(어느 단원에서 연습하는가)은 한글소리 판단이다.",
             "> 코드: L 듣기 · S 말하기 · R 읽기 · W 쓰기 + 급 + 번호(1 주제, 2 맥락, 3 기술·전략, 4 텍스트, 5 언어지식). 예: S3-2 = 3급 말하기 성취기준 2.", ""]
    for g in "123456":
        lines += [f"## {g}급", "", f"**총괄목표:** {STD['overall'][g]}", ""]
        for k in "LSRW":
            code = f"{k}{g}"
            lines += [f"### {SKILL[k]} {g}급 — 목표: {STD[code]['goal']}", "", "| 코드 | 요소 | 성취기준 | 연습 단원 |", "|---|---|---|---|"]
            for i, item in enumerate(STD[code]["items"]):
                lines.append(f"| {code}-{i+1} | {ELEM[i]} | {item} | {', '.join(MAP[code][i].split())} |")
            lines.append("")
    (HERE / "ACHIEVEMENT_MAP.md").write_text("\n".join(lines), encoding="utf-8", newline="\n")
    print("ok", sum(len(v) for v in MAP.values()), "codes")


if __name__ == "__main__":
    main()
