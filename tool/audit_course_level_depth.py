"""Audit generated course examples, localized fields, and unit practice coverage."""

import argparse
from collections import Counter, defaultdict
import csv
from dataclasses import dataclass
from functools import lru_cache
from hashlib import sha256
from itertools import groupby
import json
from pathlib import Path
import re
from statistics import mean
import subprocess
from unicodedata import normalize

if __package__:
    from .cefr_lexicon import CONNECTIVE_ENDINGS, expand_contractions, tokenize_eojeols
else:
    from cefr_lexicon import CONNECTIVE_ENDINGS, expand_contractions, tokenize_eojeols

ROOT = Path(__file__).resolve().parents[1]
PRACTICE = Path("assets/data/course_practice_units.json")
CANON = Path("assets/data/course_levels.json")
KIIQ_VOCAB = Path("tools/content_factory/lexicon/nikl_kiiq_2017_vocab.csv")
BASELINE = "da2a80354bef4a83c671779e31e6d3d24159f5b2"

# docs/CONTENT_LEVEL_BIBLE.md §B.1–B.4, ⑤ 문장 규칙.
EXAMPLE_CAP = {"A1": 8, "A2": 12, "B1": 16, "B2": 22}
CLAUSE_CAP = {"A1": 2, "A2": 2, "B1": 3}
A1_CONNECTIVES = {"고", "지만", "아서", "어서", "여서", "해서"}
A2_LATER_REPORTED_ENDINGS = {"다고", "냐고", "자고"}
OTHER_CONNECTIVES = {
    "거나", "고서", "고도", "느라고", "다가", "다면서", "다고", "더라도", "도록", "든지",
    "라고", "므로", "면서", "아도", "어도", "여도", "으면서", "자고", "자마자", "냐고", "기에",
}
CONNECTIVES = tuple(sorted(CONNECTIVE_ENDINGS | OTHER_CONNECTIVES, key=lambda ending: (-len(ending), ending)))
FUSED_CAUSAL_FORMS = ("가서", "서서", "자서", "사서", "타서", "봐서", "켜서", "써서", "라서", "러서")
DISCOURSE_WORDS = {"그리고", "그래서", "그러나", "그런데", "그렇지만", "그러니까", "따라서", "하지만"}
GO_AUXILIARIES = ("있", "싶", "나서", "나면", "난", "말았")
TIME_NOUN = re.compile(r"^(?:전|때|동안|뒤|후)(?:에|에서|에는|까지|부터|에도)?$")
TRAILING_MARKS = " .!?。？！…,;:，；：()[]〈〉《》·"
LANGUAGES = ("ko", "de", "en")
EXAMPLE_ROLES = {"조립 정본 예문", "조립 W1 예문", "조립 새 상황", "교재 핵심 표현", "번역이 붙은 어휘 예문"}
SENTENCE_BREAK = re.compile(r"[.!?。？！…]+[”’\"»)]*(?=\s+|$)")


@dataclass(frozen=True)
class Text:
    stage: str
    cefr: str
    role: str
    key: str
    ko: str

    @property
    def length(self):
        return len(self.ko.split())


def asset(path, ref):
    if ref is None:
        return (ROOT / path).read_bytes()
    return subprocess.check_output(["git", "show", f"{ref}:{path.as_posix()}"], cwd=ROOT)


def rows_by_unit(practice, canon):
    labels = {level["id"]: level["cefrLabel"] for level in canon["levels"]}
    expected = [(level["id"], unit["id"]) for level in canon["levels"] for unit in level["units"]]
    rows = [(level["id"], unit) for level in practice["levels"] for unit in level["units"]]
    if [(stage, unit["id"]) for stage, unit in rows] != expected or len(rows) != 110:
        raise ValueError("Generated unit ordering or coverage differs from the 110-unit course canon")
    return [(stage, labels[stage], unit) for stage, unit in rows]


def examples(stage, cefr, unit):
    uid = unit["id"]
    for row in unit.get("sentenceGame", []):
        key = row["id"]
        suffix = key.rsplit(".", 1)[-1]
        role = {"expression": "조립 정본 예문", "context_2": "조립 새 상황"}.get(suffix, "조립 W1 예문")
        yield Text(stage, cefr, role, key, row["targetKo"])
    if stage != "L00":
        for index, line in enumerate(unit["lessonAudio"], 1):
            # The lesson compiler uses lessonAudio for the selected key expression.
            for number, sentence in enumerate(spoken_sentences(line["textKo"]), 1):
                yield Text(stage, cefr, "교재 핵심 표현", f"{uid}.lessonAudio.{index}.{number}", sentence)
    for word, example in unit["wordExamples"].items():
        if example.get("phrase"):
            yield Text(stage, cefr, "번역이 붙은 어휘 예문", f"{uid}.wordExamples.{word}", example["phrase"])


def has_text(value):
    return isinstance(value, str) and bool(value.strip())


def check_localized(fields, key, checks, issues):
    checks["localized"] += 1
    for language in LANGUAGES:
        if not has_text(fields.get(language)):
            issues.append(f"{key}.{language} 필드 누락 또는 공백")


def spoken_sentences(text):
    start = 0
    for stop in SENTENCE_BREAK.finditer(text):
        yield text[start:stop.end()].strip()
        start = stop.end()
    if text[start:].strip():
        yield text[start:].strip()


@lru_cache(maxsize=1)
def noun_headwords():
    parts_of_speech = defaultdict(set)
    with (ROOT / KIIQ_VOCAB).open(encoding="utf-8-sig", newline="") as stream:
        for row in csv.DictReader(stream):
            parts_of_speech[row["headword"]].add(row["pos"].replace(" ", ""))
    return {word for word, tags in parts_of_speech.items() if tags <= {"명사", "의존명사", "수사"}}


def clause_boundaries(sentence):
    """Return observable boundary candidates, preserving tokens for editorial review."""
    words = [word.strip(TRAILING_MARKS) for word in tokenize_eojeols(sentence)]
    candidates = []
    for word, following in zip(words, words[1:]):
        if not word or word in DISCOURSE_WORDS:
            continue
        expanded = expand_contractions(word)
        connective = next((ending for ending in CONNECTIVES
                           if len(expanded) > len(ending) and expanded.endswith(ending)), None)
        if connective is None and word.endswith(FUSED_CAUSAL_FORMS):
            connective = "어서"
        if connective is None and word == "내려":
            connective = "어"
        if connective == "기에" and word[:-1] in noun_headwords():
            continue
        if connective == "고" and following.startswith(GO_AUXILIARIES):
            continue
        if connective:
            candidates.append((word, connective))
        elif TIME_NOUN.fullmatch(following) and word not in noun_headwords() and (
            word.endswith(("기", "는", "던")) or normalize("NFD", word[-1]).endswith(("ᆫ", "ᆯ"))
        ):
            candidates.append((word, following))
    return candidates


def clause_warning(cefr, boundaries):
    count = 1 + len(boundaries)
    if count > CLAUSE_CAP[cefr]:
        return "절 수 상한 후보"
    if cefr == "A1" and any(ending not in A1_CONNECTIVES for _, ending in boundaries):
        return "A1 두 절 연결 어미 확인"
    if cefr == "A2" and any(ending in A2_LATER_REPORTED_ENDINGS for _, ending in boundaries):
        return "A2 예문 간접 인용 급수 확인"
    return ""


def audio_kind(clips):
    if len({clip["speaker"] for clip in clips}) > 1:
        return "여러 화자의 대화"
    if len(clips) > 1:
        return "한 화자의 여러 클립"
    if sum(1 for _ in spoken_sentences(clips[0]["textKo"])) > 1:
        return "한 클립에 여러 문장"
    return "한 클립에 한 문장 이하"


def collect(rows):
    texts, content_counts, skills, media, unit_rows = [], Counter(), Counter(), Counter(), []
    checks, issues = Counter(), []

    def add_audio(stage, cefr, key, channel, clips):
        if not clips:
            return
        media[stage, channel, audio_kind(clips)] += 1
        joined = " ".join(line["textKo"] for line in clips)
        texts.append(Text(stage, cefr, f"{channel} 전체", key, joined))
        texts.extend(Text(stage, cefr, f"{channel} 개별 클립", f"{key}.{index}", clip["textKo"])
                     for index, clip in enumerate(clips, 1))

    for stage, cefr, unit in rows:
        uid = unit["id"]
        unit_examples = list(examples(stage, cefr, unit))
        texts.extend(unit_examples)
        for example in unit_examples:
            content_counts[stage, example.role] += 1
        for field in ("title", "lesson", "usageNote"):
            if field in unit:
                check_localized(unit[field], f"{uid}.{field}", checks, issues)
        for word, example in unit["wordExamples"].items():
            if "phrase" in example:
                check_localized({"ko": example["phrase"], "de": example.get("phraseDe"),
                                 "en": example.get("phraseEn")}, f"{uid}.wordExamples.{word}", checks, issues)

        sentences = {}
        for sentence in unit.get("sentenceGame", []):
            localized = {"ko": sentence["targetKo"], "de": sentence.get("promptDe"),
                         "en": sentence.get("promptEn")}
            check_localized(localized, sentence["id"], checks, issues)
            sentences[sentence["id"]] = localized

        for cloze in unit.get("clozeGame", []):
            content_counts[stage, "빈칸 문항"] += 1
            key = cloze["id"]
            localized = {"ko": cloze["fullKo"], "de": cloze.get("de"), "en": cloze.get("en")}
            check_localized(localized, key, checks, issues)
            if localized != sentences.get(key.replace(".cloze.", ".satz.", 1)):
                issues.append(f"{key} 조립 문항의 한·독·영 원문과 불일치")
            sentence = cloze["sentenceKo"]
            if sentence.count("＿＿＿") != 1 or sentence.replace("＿＿＿", cloze["answer"]) != cloze["fullKo"]:
                issues.append(f"{key} 빈칸을 복원한 문장과 원문 불일치")

        add_audio(stage, cefr, uid, "교재 낭독", unit["lessonAudio"])
        for index, reading in enumerate(unit.get("reading", []), 1):
            add_audio(stage, cefr, f"{uid}.reading.{index}", "읽기 보조", reading.get("audio", []))

        counts = Counter()
        for field in ("items", "objectivePractice"):
            for item in unit.get(field, []):
                key, skill = item["id"], item["skill"]
                counts[field, skill] += 1
                skills[stage, item["role"], skill] += 1
                for text_field in ("prompt", "feedback"):
                    check_localized(item.get(text_field, {}), f"{key}.{text_field}", checks, issues)
                criteria = item.get("criteria")
                criteria_ko = item.get("criteriaKo")
                if criteria is not None or criteria_ko:
                    checks["criteria"] += 1
                    for lang in ("de", "en"):
                        local = (criteria or {}).get(lang)
                        if (not isinstance(local, list) or not criteria_ko
                                or len(local) != len(criteria_ko) or not all(has_text(v) for v in local)):
                            issues.append(f"{key}.criteria.{lang} 항목 수 또는 내용 불일치")
                for text_field, role in (("sourceKo", "과제 제시문"), ("modelKo", "과제 모범 응답")):
                    if text := item.get(text_field):
                        texts.append(Text(stage, cefr, role, f"{key}.{text_field}", text))
                if prompt_ko := item.get("prompt", {}).get("ko"):
                    texts.append(Text(stage, cefr, "과제 지시문", f"{key}.prompt.ko", prompt_ko))
                for audio_field, label in (("audio", "과제 입력"), ("partnerAudio", "상대역 대사"),
                                           ("modelAudio", "응답 보조")):
                    add_audio(stage, cefr, key, label, item.get(audio_field, []))
                if skill == "listening":
                    clips = item.get("audio", [])
                    counts["audio", "listening"] += bool(clips)
                    if not clips:
                        issues.append(f"{key} 듣기 입력 음원 지시 누락")
                if skill == "speaking":
                    counts["partnerAudio", "speaking"] += bool(item.get("partnerAudio"))
                    counts["recorded", "speaking"] += item.get("responseMode") == "recorded"
        unit_rows.append((uid, counts))
    return texts, content_counts, skills, media, unit_rows, checks, issues


def cell(value):
    return " ".join(str(value).split()).replace("|", "&#124;")


def table(headers, rows):
    return [
        "| " + " | ".join(headers) + " |",
        "| " + " | ".join(["---"] * len(headers)) + " |",
        *("| " + " | ".join(map(cell, row)) + " |" for row in rows),
    ]


def measures(texts):
    for entry in texts:
        if entry.role.endswith(" 전체"):
            # Clip-level rows already describe these sentences without double counting.
            continue
        sentences = list(spoken_sentences(entry.ko))
        for index, sentence in enumerate(sentences, 1):
            boundaries = clause_boundaries(sentence) if entry.cefr in CLAUSE_CAP else []
            applies = entry.role in EXAMPLE_ROLES and entry.cefr in CLAUSE_CAP
            flag = clause_warning(entry.cefr, boundaries) if applies else ""
            yield dict(stage=entry.stage, cefr=entry.cefr, role=entry.role, id=entry.key,
                       sentences_in_item=len(sentences), sentence_index=index,
                       eojeol=len(sentence.split()),
                       clause_candidates=len(boundaries) + 1 if entry.cefr in CLAUSE_CAP else "",
                       clause_candidate_tokens=" / ".join(f"{word} ({ending})" for word, ending in boundaries),
                       clause_rule_applies=applies, flag=flag, ko=sentence)


def activity_load_row(stage, cefr, unit_id, section, task):
    source = task.get("sourceKo", "")
    prompts = task.get("prompt", {})
    model = task.get("modelKo", "")
    clips = task.get("audio", [])
    partner = task.get("partnerAudio", [])
    criteria = task.get("criteriaKo") or task.get("criteria", {}).get("ko", [])
    learner_turns = max(1, len(partner) + bool(task.get("learnerOpens"))) if partner else 1
    return {
        "stage": stage,
        "cefr": cefr,
        "unit_id": unit_id,
        "section": section,
        "id": task["id"],
        "skill": task.get("skill", ""),
        "kind": task.get("kind", ""),
        "source_paragraphs": sum(bool(p.strip()) for p in re.split(r"\n\s*\n", source)),
        "source_sentences": sum(1 for _ in spoken_sentences(source)),
        "source_eojeol": len(source.split()),
        "prompt_ko_eojeol": len(prompts.get("ko", "").split()),
        "prompt_de_words": len(prompts.get("de", "").split()),
        "prompt_en_words": len(prompts.get("en", "").split()),
        "model_sentences": sum(1 for _ in spoken_sentences(model)),
        "model_eojeol": len(model.split()),
        "rubric_points": len(criteria),
        "choices": len(task.get("choices", [])),
        "input_clips": len(clips),
        "input_speaker_turns": sum(1 for _ in groupby(clips, key=lambda clip: clip.get("speaker"))),
        "input_sentences": sum(sum(1 for _ in spoken_sentences(clip["textKo"])) for clip in clips),
        "input_eojeol": sum(len(clip["textKo"].split()) for clip in clips),
        "input_configured_pause_ms": sum(clip.get("pauseMs", 0) for clip in clips),
        "partner_clips": len(partner),
        "learner_response_turns": learner_turns if section != "lesson" else 0,
        "partner_eojeol": sum(len(clip["textKo"].split()) for clip in partner),
        "partner_configured_pause_ms": sum(clip.get("pauseMs", 0) for clip in partner),
    }


def activity_load(rows, practice):
    for stage, cefr, unit in rows:
        uid = unit["id"]
        yield activity_load_row(stage, cefr, uid, "lesson", {
            "id": f"{uid}.lesson",
            "skill": "reading",
            "sourceKo": unit["lesson"]["ko"],
        })
        for section in ("items", "objectivePractice"):
            for task in unit.get(section, []):
                yield activity_load_row(stage, cefr, uid, section, task)
        for row in unit.get("sentenceGame", []):
            yield activity_load_row(stage, cefr, uid, "sentenceGame", {
                "id": row["id"], "kind": "sentence", "modelKo": row["targetKo"],
                "prompt": {"de": row["promptDe"], "en": row["promptEn"]},
            })
        for row in unit.get("clozeGame", []):
            yield activity_load_row(stage, cefr, uid, "clozeGame", {
                "id": row["id"], "kind": "cloze", "sourceKo": row["sentenceKo"],
                "modelKo": row["fullKo"], "prompt": {"de": row["de"], "en": row["en"]},
                "choices": [row["answer"], *row["distractors"]],
            })
    cefr_by_stage = {stage: cefr for stage, cefr, _ in rows}
    for level in practice["levels"]:
        stage = level["id"]
        for task in level["gate"]["items"]:
            yield activity_load_row(stage, cefr_by_stage[stage], "", "gate", task)


def write_rows(path, rows):
    rows = iter(rows)
    first = next(rows)
    with path.open("w", encoding="utf-8", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=first, delimiter="\t", lineterminator="\n")
        writer.writeheader()
        writer.writerow(first)
        writer.writerows(rows)


def render(rows, baseline_rows, source_digest, source_label, baseline):
    texts, contents, skills, media, units, checks, issues = collect(rows)
    baseline_examples = {entry for stage, cefr, unit in baseline_rows for entry in examples(stage, cefr, unit)}
    levels = dict((stage, cefr) for stage, cefr, _ in rows)
    cap_violations = defaultdict(list)
    longest = defaultdict(list)
    for entry in texts:
        longest[entry.cefr, entry.role].append(entry)
        cap = EXAMPLE_CAP.get(entry.cefr)
        if entry.role in EXAMPLE_ROLES and cap is not None and entry.length > cap:
            category = "기준 SHA와 동일한 기존 예문" if entry in baseline_examples else "추가·수정 초안 예문"
            cap_violations[category].append(entry)
    total_skills = Counter()
    for (_, _, skill), count in skills.items():
        total_skills[skill] += count
    no_listening = sum(n["items", "listening"] + n["objectivePractice", "listening"] == 0 for _, n in units)
    no_speaking = sum(n["items", "speaking"] + n["objectivePractice", "speaking"] == 0 for _, n in units)
    result = [
        "# 교재 110개 단원 분량·구성 자동 감사", "",
        f"- 입력 {source_label}, `{PRACTICE.as_posix()}` SHA-256 `{source_digest}`",
        f"- 비교 기준 `{baseline}`. 단계와 단원 순서를 `{CANON.as_posix()}`에서 대조했다.",
        "- 단원 과제는 필수·복습 등에 쓰이는 items 및 목표 연습 objectivePractice를 각각 센다. 관문 및 독립 게임 라이브러리는 범위 밖이다.",
        "- 어절은 공백 단위로 센다. 길이 상한은 레벨 바이블 §B.1–B.4의 A1 8, A2 12, B1 16, B2 22어절이며 예문에만 적용했다. 조립·빈칸이 공유하는 문장은 조립 예문에서 한 번만 잰다.",
        "- 교재 핵심 표현은 입문을 제외한 교재 낭독에서 문장부호를 기준으로 나눴다. 과제 제시문·모범 응답·음원은 별도 역할로 보고한다. C1/C2는 정량 상한이 없어 관찰값만 제시한다.",
        "- 절 수는 A1~B1 예문에서 연결 어미와 일부 시간절 표지를 찾아 검수 후보를 만든다. 동음이의어와 표시가 없는 내포절은 편집 판정이 필요하다. 문법·어휘 급수, 번역 의미, 오답의 유일성과 자연스러움도 자동 결과로 확정하지 않는다.",
        "", "## 단계별 과제 수", "",
        f"단원 {len(units)}개에서 듣기 {total_skills['listening']}개, 말하기 {total_skills['speaking']}개, "
        f"읽기 {total_skills['reading']}개, 쓰기 {total_skills['writing']}개를 집계했다. "
        f"듣기 과제가 없는 단원은 {no_listening}개, 말하기 과제가 없는 단원은 {no_speaking}개다.", "",
        *table(("단계", "CEFR", "역할", "듣기", "말하기", "읽기", "쓰기"), (
            (stage, levels[stage], role, *(skills[stage, role, s] for s in ("listening", "speaking", "reading", "writing")))
            for stage, role in sorted({(stage, role) for stage, role, _ in skills})
        )),
        "", "## 단계별 예문·빈칸 수", "",
        *table(("단계", "CEFR", "역할", "수"), ((stage, levels[stage], role, count)
                                               for (stage, role), count in sorted(contents.items()))),
        "", "## A1–B2 예문 어절 상한 초과", "",
        "기준 자산의 단계·역할·ID·한국어 문장과 완전히 일치하는 항목을 기존 예문으로 분류했다.",
    ]
    for category in ("기준 SHA와 동일한 기존 예문", "추가·수정 초안 예문"):
        entries = cap_violations[category]
        result.extend(["", f"### {category} ({len(entries)}건)", ""])
        if entries:
            result.extend(table(("CEFR", "역할", "ID", "어절", "상한", "한국어"),
                                ((v.cefr, v.role, v.key, v.length, EXAMPLE_CAP[v.cefr], v.ko) for v in entries)))
        else:
            result.append("해당 항목 없음.")
    clause_measures = [row for row in measures(texts) if row["clause_rule_applies"]]
    flagged = [row for row in clause_measures if row["flag"]]
    result.extend(["", "## A1–B1 예문 절 수 검수 후보", "",
                   f"예문 문장 {len(clause_measures)}개에서 {len(flagged)}개를 표시했다.",
                   "두 절의 A1 예문은 -고·-지만·-아서/-어서 계열을 확인한다. A2에서 -다고·-냐고·-자고 형태를 발견하면 간접 인용의 급수를 다시 읽는다. 안내 지시와 지문·응답은 별도 역할로 기록한다.",
                   "", *table(("급", "ID", "추정 절 수", "연결 단서", "판정 요청", "문장"),
                              ((row["cefr"], row["id"], row["clause_candidates"], row["clause_candidate_tokens"],
                                row["flag"], row["ko"]) for row in flagged))])
    result.extend(["", "## 듣기 입력과 보조 음원", "",
                   "화자 메타데이터와 클립 수를 사용했다. 한 클립에 여러 문장이 든 낭독의 문장 수는 문장부호로 추정했다.",
                   "",
                   *table(("단계", "채널", "구성", "묶음 수"), ((*key, count) for key, count in sorted(media.items()))),
                   "", "## 레벨·역할별 어절 수와 최장 항목", "",
                   *table(("CEFR", "역할", "항목 수", "평균", "최장 어절", "최장 ID", "한국어"),
                          ((cefr, role, len(group), f"{mean(e.length for e in group):.1f}", top.length, top.key, top.ko)
                           for (cefr, role), group in longest.items()
                           for top in [max(group, key=lambda entry: (entry.length, entry.key))])),
                   "", "## 독일어·영어 필드 완결성", "",
                   f"현지화 필드 묶음 {checks['localized']}개와 채점 기준 묶음 {checks['criteria']}개를 검사했다.",
                   "빈칸의 3언어 원문과 대응 조립 문항 및 빈칸 복원도 대조했다.",
                   "낱말 설명의 한국어 인용, 한국어 제시문과 모델 답안은 스키마에서 요구하는 필드만 점검했다.",
                   "", f"구조 이슈 {len(issues)}건.",
                   *(f"- {issue}" for issue in issues),
                   "", "## 단원별 듣기·말하기 과제 수", "",
                   *table(("단원", "듣기 items", "듣기 목표", "듣기 입력 있음", "말하기 items", "말하기 목표",
                           "말하기 상대역 음원", "말하기 녹음 지시 필드"),
                          ((uid, n["items", "listening"], n["objectivePractice", "listening"], n["audio", "listening"],
                            n["items", "speaking"], n["objectivePractice", "speaking"],
                            n["partnerAudio", "speaking"], n["recorded", "speaking"])
                           for uid, n in units))])
    return "\n".join(result) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-ref", help="Audit assets at a Git ref instead of the current worktree")
    parser.add_argument("--baseline-ref", default=BASELINE, help="Git ref identifying exact legacy examples")
    parser.add_argument("--out", type=Path, help="Write UTF-8 Markdown here instead of stdout")
    parser.add_argument("--items-tsv", type=Path, help="Write a sentence-by-sentence audit table")
    parser.add_argument("--tasks-tsv", type=Path, help="Write lesson, exercise, game and gate workload by ID")
    args = parser.parse_args()
    practice_source = asset(PRACTICE, args.source_ref)
    practice = json.loads(practice_source)
    rows = rows_by_unit(practice, json.loads(asset(CANON, args.source_ref)))
    baseline = rows_by_unit(json.loads(asset(PRACTICE, args.baseline_ref)),
                            json.loads(asset(CANON, args.baseline_ref)))
    report = render(rows, baseline, sha256(practice_source).hexdigest(),
                    args.source_ref or "현재 작업 공간", args.baseline_ref)
    if args.out:
        args.out.write_text(report, encoding="utf-8")
    else:
        print(report, end="")
    if args.items_tsv:
        write_rows(args.items_tsv, measures(collect(rows)[0]))
    if args.tasks_tsv:
        write_rows(args.tasks_tsv, activity_load(rows, practice))


if __name__ == "__main__":
    main()
