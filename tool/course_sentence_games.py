"""Build sentence tiles from examples explicitly taught in the selected lesson."""
import csv
import json
import re
from collections import Counter
from functools import lru_cache
from pathlib import Path


@lru_cache(maxsize=1)
def glosses():
    path = (Path(__file__).resolve().parents[1] / "docs/curriculum/level_canon"
            / "lessons/sentence_game_glosses.tsv")
    with path.open(encoding="utf-8", newline="") as stream:
        rows = list(csv.DictReader(stream, delimiter="\t"))
    indexed = {r["unit"]: r for r in rows}
    if len(indexed) != len(rows):
        raise ValueError("Duplicate unit in sentence game glosses")
    return indexed


@lru_cache(maxsize=1)
def variant_glosses():
    path = (Path(__file__).resolve().parents[1] / "docs/curriculum/level_canon"
            / "lessons/sentence_game_variants.tsv")
    with path.open(encoding="utf-8-sig", newline="") as stream:
        variants = {}
        for row in csv.DictReader(stream, delimiter="\t"):
            uid = row["unit"]
            if uid in variants or not all(row.values()):
                raise ValueError(f"{uid}: duplicate or incomplete game variant")
            variants[uid] = row
    if variants.keys() != glosses().keys():
        raise ValueError("A context variant is required for every general unit")
    return variants


@lru_cache(maxsize=1)
def reviewed_orders():
    path = (Path(__file__).resolve().parents[1] / "docs/curriculum/level_canon"
            / "lessons/sentence_game_orders.tsv")
    orders = {}
    with path.open(encoding="utf-8", newline="") as stream:
        for row in csv.DictReader(stream, delimiter="\t"):
            target, alternative = row["target_ko"], row["alternative_ko"]
            target_tiles = Counter(word.strip(".,!?…") for word in target.split())
            alternate_tiles = Counter(word.strip(".,!?…") for word in alternative.split())
            if target == alternative or target_tiles != alternate_tiles:
                raise ValueError(f"{row['id']}: alternative must rearrange the same tiles")
            orders.setdefault(row["id"], []).append((target, alternative))
    return orders


def unit_sentences(unit):
    uid = unit["id"]
    if uid.startswith("L00."):
        return []
    row = glosses()[uid]
    notes = [n["textKo"] for n in unit["teachingNotes"]
             if n["labelKo"].startswith("핵심 표현")]
    if not any(row["ko"] in note for note in notes):
        raise ValueError(f"{uid}: sentence changed in manuscript; review both translations")
    stage = int(uid[1:3])
    level = ("a1", "a2", "b1", "b2", "c1", "c2")[(stage - 1) // 2]
    def sentence(key, ko, de, en):
        if not (len(ko.split()) >= 2 and de.strip() and en.strip()):
            raise ValueError(f"{uid}: incomplete playable sentence")
        if re.search(r"[→\[\]]", ko):
            raise ValueError(f"{uid}: editorial annotation in sentence")
        sid = f"{uid}.satz.{key}"
        result = dict(id=sid, level=level, targetKo=ko,
                      promptDe=de, promptEn=en, distractors=[], vocabKo="")
        if orders := reviewed_orders().get(sid):
            if any(target != ko for target, _ in orders):
                raise ValueError(f"{sid}: review alternative orders after changing the taught sentence")
            result["acceptedOrders"] = [alternative for _, alternative in orders]
        return result
    result = [sentence("expression", row["ko"], row["de"], row["en"])]
    for ref in unit.get("w1ExampleReferences", []):
        example = ref["example"]
        adapted = adaptations().get(f"{uid}.satz.{ref['vocabId']}")
        if adapted:
            if adapted["sourceKo"] != example["ko"]:
                raise ValueError(f"{uid}: W1 source changed, review the course adaptation")
            example = adapted
        result.append(sentence(ref["vocabId"], example["ko"], example["de"], example["en"]))
    variant = variant_glosses()[uid]
    limit = {"a1": 8, "a2": 12, "b1": 16, "b2": 22}.get(level)
    if limit is not None and len(variant["ko"].split()) > limit:
        raise ValueError(f"{uid}: game variant exceeds {limit} eojeol")
    if any(entry["targetKo"] == variant["ko"] for entry in result):
        raise ValueError(f"{uid}: game variant repeats an existing example")
    result.append(sentence("context_2", variant["ko"], variant["de"], variant["en"]))
    return result


@lru_cache(maxsize=1)
def adaptations():
    path = Path(__file__).resolve().parents[1] / "docs/curriculum/level_canon/lessons/game_example_adaptations.json"
    return json.loads(path.read_text(encoding="utf-8"))


def _gap_tokens(target):
    return list(re.finditer(r"[가-힣0-9]+", target))


def _cloze(taught, row, slot):
    """Use the English/German meaning to distinguish plausible gap completions."""
    target = taught["targetKo"]
    answer = row["gap"]
    if slot.group() != answer:
        raise ValueError(f"{taught['id']}: gap no longer matches the taught sentence")
    blank = target[:slot.start()] + "＿＿＿" + target[slot.end():]
    bank = [row["wrong_a"], row["wrong_b"]]
    if len(set([answer, *bank])) != 3:
        raise ValueError(f"{taught['id']}: gap choices must be distinct")
    return dict(id=taught["id"].replace(".satz.", ".cloze.", 1),
                level=taught["level"], sentenceKo=blank, answer=answer,
                fullKo=target, de=taught["promptDe"], en=taught["promptEn"],
                distractors=bank)


def unit_cloze(uid, sentences):
    primary = sentences[0]
    row = glosses()[uid]
    first = _cloze(primary, row,
                   _gap_tokens(primary["targetKo"])[int(row["token_index"])])

    variant = sentences[-1]
    row = variant_glosses()[uid]
    tokens = _gap_tokens(variant["targetKo"])
    matching = [token for token in tokens if token.group() == row["gap"]]
    if len(matching) != 1:
        raise ValueError(f"{uid}: game variant gap must occur exactly once")
    visible = {token.group() for token in tokens}
    choices = (row["wrong_a"], row["wrong_b"])
    if any(word in visible or not re.fullmatch(r"[가-힣0-9]+", word) for word in choices):
        raise ValueError(f"{uid}: game variant distractor is visible or not one token")
    return [first, _cloze(variant, row, matching[0])]
