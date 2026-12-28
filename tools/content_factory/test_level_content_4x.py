#!/usr/bin/env python3
"""Regressions for the promoted Batch 09/10 4x content remainder.

Run with:
    python3 -m unittest tools/content_factory/test_level_content_4x.py
"""

from __future__ import annotations

import copy
import csv
import json
from pathlib import Path
import sys
import unittest


SCRIPT_DIR = Path(__file__).resolve().parent
if str(SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPT_DIR))
if str(SCRIPT_DIR / "data") not in sys.path:
    sys.path.insert(0, str(SCRIPT_DIR / "data"))

import build_level_content_4x as builder
from integrate_scenario_batch import integrate
import relevel_ledger
from rr_romanize import romanize_korean
from validate_promoted_batch import validate as validate_promoted_batch
import validate_promoted_batch as promotion
import scenario_store
from vocab_headword_continuity import reviewed_headword_aliases


BATCH_06_CLOZE = SCRIPT_DIR / "drafts" / "c2_batch06_cloze_b1_c2.json"
BATCH_06_SATZ = SCRIPT_DIR / "drafts" / "c2_batch06_satz_b1_c2.json"
BATCH_06_SMALLTALK = SCRIPT_DIR / "drafts" / "c2_batch06_smalltalk_b1_c2.json"
BATCH_06_SCENARIOS = SCRIPT_DIR / "drafts" / "c1_batch06_scenarios_b1_c2.json"
BATCH_09_MANIFEST = SCRIPT_DIR / "drafts" / "batch_09_4x_manifest.json"
BATCH_10_MANIFEST = SCRIPT_DIR / "drafts" / "batch_10_4x_manifest.json"
LIVE_SATZ = SCRIPT_DIR.parents[1] / "assets" / "data" / "satz_sentences.json"
CANONICAL_SCENARIO_RUNTIME = (
    json.loads(
        (
            SCRIPT_DIR.parents[1]
            / "assets"
            / "data"
            / "curriculum_manifest.json"
        ).read_text(encoding="utf-8")
    ).get("scenarioCorpusGeneration")
    == "canonical_120_v1"
)


def _json_ids(path: Path, collection: str) -> set[str]:
    payload = json.loads(path.read_text(encoding="utf-8"))
    return {str(item["id"]) for item in payload[collection]}


def _live_ids(path: Path, collection: str) -> set[str]:
    return _json_ids(path, collection)


class RevisedRomanizationTest(unittest.TestCase):
    def test_keeps_spaces_and_romanizes_hangul(self) -> None:
        self.assertEqual(romanize_korean("한글 소리"), "hangeul sori")
        self.assertEqual(romanize_korean("우체국"), "ucheguk")


class PackSourceTest(unittest.TestCase):
    def test_authored_packs_are_unique_korea_level_sets(self) -> None:
        packs = builder.load_packs()
        self.assertEqual(len(packs), 48)
        vocab, live_korean, _by_level_words, _used_satz, _live_scenarios = builder.load_live()
        # Keep authored pack records frozen. A deliberate headword correction
        # must be an exact, validated editorial successor of the same live ID.
        validate_promoted_batch(BATCH_09_MANIFEST)
        successors = promotion._editorial_successors(
            root=builder.ROOT, manifest_path=BATCH_09_MANIFEST,
        )
        live_by_id = {row["id"]: row for row in vocab}
        aliases = reviewed_headword_aliases(vocab)
        authored_pack_ids = {pack["packId"] for pack in packs}
        # tools/content_factory/data/packs/<packId>.json is a frozen record
        # of what a pack was *authored* with (task T2.9a report; relevel_
        # bundle.py's pack-level moves keep it in sync via
        # sync_pack_source_files, but it never tracks a *word*-level
        # tool/relevel_vocab.py move -- that would mean editorially
        # replacing one of a pack's 12 authored headwords, which is a
        # content decision this tool must not make on its own). A word the
        # ledger records as relevel-moved may now live under a pack_id
        # outside authored_pack_ids without that being a genuine headword
        # collision -- it is the same single live row its origin pack still
        # (correctly, archivally) lists, just relocated. Excluding only
        # ledgered ids' own korean text leaves every other pack_id's words
        # -- the actual "some other still-live pack teaches this same
        # headword" signal this check exists for -- fully intact.
        ledger = relevel_ledger.load_ledger()
        other_live_korean = {
            row["korean"]
            for row in vocab
            if (row.get("pack_id") or "") not in authored_pack_ids
            and ledger.get("vocab", row.get("id") or "") is None
        }
        headwords: list[str] = []
        by_level: dict[str, int] = {}
        for pack in packs:
            words = pack["words"]
            self.assertEqual(len(words), 12, pack["packId"])
            # A relevel_bundle.py pack move keeps packId/level in lockstep
            # (sync_pack_source_files writes both together) -- a mismatch
            # here would mean a source was hand-edited (or synced) wrong.
            self.assertTrue(
                pack["packId"].startswith(f"{pack['level']}_"),
                f"{pack['packId']}: packId does not start with its own level {pack['level']!r}_",
            )
            by_level[pack["level"]] = by_level.get(pack["level"], 0) + 1
            for row in words:
                korean, _german, _english, _pos_de, _pos_en, example_ko, _de, _en = row
                # -하다 headwords inflect naturally: 제출하기, 습득한, etc.
                # Requiring the dictionary form would reward unnatural Korean
                # such as "제출하다 전에" instead of "제출하기 전에".
                appears = korean in example_ko or (
                    _pos_de == "Verb" and korean.endswith("다") and len(korean) > 2
                    and (
                        korean[:-1] in example_ko
                        or (korean.endswith("하다") and korean[:-2] in example_ko)
                    )
                )
                self.assertTrue(appears, f"{pack['packId']}: {korean} absent from {example_ko}")
                live_headword = korean
                corrections = [
                    entry for (kind, _ident), entry in successors.items()
                    if kind == "vocab"
                    and entry["before"].get("pack_id") == pack["packId"]
                    and entry["before"].get("korean") == korean
                    and entry["after"].get("korean") != korean
                ]
                self.assertLessEqual(len(corrections), 1, pack["packId"])
                if corrections:
                    entry = corrections[0]
                    live_headword = entry["after"]["korean"]
                    # A later reviewed rename of the corrected headword keeps
                    # the corrected label as its storage key.
                    if live_headword in aliases:
                        live_headword = aliases[live_headword]["korean"]
                    self.assertEqual(live_by_id[entry["id"]]["korean"], live_headword)
                if korean in aliases:
                    live_headword = aliases[korean]["korean"]
                self.assertNotIn(live_headword, other_live_korean, pack["packId"])
                self.assertIn(live_headword, live_korean, pack["packId"])
                headwords.append(live_headword)
        self.assertEqual(len(headwords), 576)
        self.assertEqual(len(set(headwords)), 576)
        # Batch 09/10 originally authored exactly 8 packs per level, but a
        # relevel_bundle.py pack move can since shift any of these 48
        # across levels (12 have, as of this ledger) -- the count that
        # stays true regardless of which level each pack now lives at is
        # the total, not a hard-coded even split (task T2.9a report).
        self.assertEqual(sum(by_level.values()), 48)
        self.assertEqual(set(by_level), set(builder.LEVELS))

    def test_grammar_quiz_focus_occurs_once_in_examples(self) -> None:
        rows = builder.grammar_records()
        self.assertEqual(len(rows), 24)
        for row in rows:
            self.assertEqual(row["example_german"].count(row["quiz_focus_de"]), 1, row["id"])
            self.assertEqual(row["example_en"].count(row["quiz_focus_en"]), 1, row["id"])
            distractors = row["quiz_distractor_ids"].split("|")
            self.assertEqual(len(distractors), 3, row["id"])
            self.assertNotIn(row["id"], distractors)


class Batch09ReviewDraftTest(unittest.TestCase):
    def test_manifest_counts_and_overlay_pass(self) -> None:
        manifest = json.loads(BATCH_09_MANIFEST.read_text(encoding="utf-8"))
        self.assertEqual(manifest["status"], "merged")
        self.assertEqual(manifest["batch"], "09")
        self.assertEqual(manifest["recordCount"], 1764)
        self.assertEqual(len(manifest["vocabPacks"]), 48)
        self.assertTrue(manifest["requiresCompleteSentenceDerivations"])
        orders = {level: [] for level in builder.LEVELS}
        for pack in manifest["vocabPacks"]:
            orders[pack["level"]].append(pack["orderInLevel"])
        builder.refresh_live_id_starts()
        for level, values in orders.items():
            self.assertEqual(values, list(range(values[0], values[0] + 8)))
            # Batch 09 는 더 이상 live 의 맨 끝이 아니다 (2026-08-18 Batch 12 승격).
            # 이 센서의 값은 "초안이 live 와 팩 순서를 다투지 않는다" 이므로
            # 등호가 아니라 하한으로 지킨다.
            self.assertGreaterEqual(
                builder.PACK_ORDER_START[level], values[-1] + 1
            )
        promoted_count, inventory = validate_promoted_batch(BATCH_09_MANIFEST)
        self.assertEqual(promoted_count, 1764)
        # Batch 12 이후 Batch 20까지 추가된 live 어휘 2420 + PR-L3a Batch 23
        # (a1_particles_in_use_1 보충 8행, 2026-09-08) + Batch 23 2차
        # (a1_first_class_1 신규 9행, 2026-09-09) + Batch 24 소형 팩 보충
        # 62행(A1 14·A2 24·B1 10·B2 14, 2026-09-09) + C3-T2 Batch 25 A1
        # 보강 64행(19 팩 12/12 완성, 2026-09-15) - C2d-2 vocab_a1_0141
        # 삭제 1행(Jin: "아예 쓰지 말자", 2026-09-16, a1_numbers_2 12->11)
        # + C3-T3 Batch 26/27/28 A1 보강 192행(66+63+63, 15 신규 팩 포함,
        # 2026-09-16) + C3-T4 Batch 29 A1 보강 64행(용언 중심, 6 신규 팩
        # 포함, 2026-09-16) + C3-T5 Batch 30 A1 보강 62행(기능어 중심, 6
        # 신규 팩 포함, 마지막 A1 보강 배치, 2026-09-16) + C3-T5 Batch 31
        # A2 보강 64행(첫 A2 승격, 1 신규 팩 포함, 2026-09-16)을 함께 센다.
        # C2 honorific-context and argument-scope packs each add 12 rows
        # (batches 35 and 37, merged into main 80f82470).
        # C3-T6 (2026-11-25): A2 Batches 32-34 add 192 rows (16 new packs).
        # C3-T7 (2026-11-26): A2 Batch 42 adds 14 rows.
        # C3-T8 (2026-11-27): Batches 43-45 (B1/C1/A2) add 178 rows.
        self.assertEqual(inventory["vocab"], 3352)
        self.assertEqual(len(manifest["vocabPacks"]), 48)

    def test_review_ledgers_are_original_drafts(self) -> None:
        manifest = json.loads(BATCH_09_MANIFEST.read_text(encoding="utf-8"))
        for artifact in manifest["artifacts"]:
            with (SCRIPT_DIR.parents[1] / artifact["review"]).open(
                encoding="utf-8-sig",
                newline="",
            ) as handle:
                rows = list(csv.DictReader(handle))
            self.assertEqual(len(rows), artifact["count"], artifact["kind"])
            for row in rows:
                self.assertEqual(row["상태"], "approved")
                self.assertIn("rights: original", row["field_notes"])
                self.assertTrue(str(row.get("jin_memo") or "").strip())

    def test_ids_do_not_collide_with_live_or_batch_06(self) -> None:
        cloze_09 = _json_ids(SCRIPT_DIR / "drafts" / "c2_batch09_cloze_a1_c2.json", "items")
        satz_09 = _json_ids(SCRIPT_DIR / "drafts" / "c2_batch09_satz_a1_c2.json", "items")
        smalltalk_09 = _json_ids(
            SCRIPT_DIR / "drafts" / "c2_batch09_smalltalk_a1_c2.json",
            "phrases",
        )
        live_cloze = _live_ids(SCRIPT_DIR.parents[1] / "assets" / "data" / "cloze.json", "items")
        live_satz = _live_ids(LIVE_SATZ, "items")
        live_smalltalk = _live_ids(
            SCRIPT_DIR.parents[1] / "assets" / "data" / "smalltalk.json",
            "phrases",
        )
        self.assertTrue(cloze_09 <= live_cloze)
        self.assertTrue(satz_09 <= live_satz)
        self.assertTrue(smalltalk_09 <= live_smalltalk)
        self.assertFalse(cloze_09 & _json_ids(BATCH_06_CLOZE, "items"))
        self.assertFalse(satz_09 & _json_ids(BATCH_06_SATZ, "items"))
        self.assertFalse(smalltalk_09 & _json_ids(BATCH_06_SMALLTALK, "phrases"))


class Batch10KoreanQualityTest(unittest.TestCase):
    def test_copy_merge_preserves_routing_answers_and_audio(self) -> None:
        current = {
            "id": "a1_demo",
            "level": "a1",
            "courseUnitId": "a1_original_unit",
            "conceptIds": ["concept_original"],
            "shelf": "a1_daily",
            "backdrop": "home",
            "grammarBlock": {
                "id": "grammar_original",
                "title": {"ko": "old", "de": "alt", "en": "old"},
                "explanation": {"ko": "old", "de": "alt", "en": "old"},
            },
            "quests": [
                {
                    "id": "quest_a1_demo_hear",
                    "type": "hoerverstehen",
                    "conceptIds": ["concept_original"],
                    "data": {
                        "audioKo": "그대로 듣는 문장",
                        "options": ["정답", "옛 오답"],
                        "correctIndex": 0,
                    },
                }
            ],
        }
        rewritten = copy.deepcopy(current)
        rewritten["courseUnitId"] = "a1_wrong_unit"
        rewritten["conceptIds"] = ["concept_wrong"]
        rewritten["grammarBlock"]["title"]["en"] = "natural title"
        rewritten["grammarBlock"]["explanation"]["en"] = "natural explanation"
        rewritten["quests"][0]["conceptIds"] = ["concept_wrong"]
        rewritten["quests"][0]["data"]["options"][1] = "장면 오답"

        merged = builder._merge_humanized_scenario_copy(current, rewritten)

        self.assertEqual(merged["courseUnitId"], "a1_original_unit")
        self.assertEqual(merged["conceptIds"], ["concept_original"])
        self.assertEqual(
            merged["quests"][0]["conceptIds"], ["concept_original"]
        )
        self.assertEqual(merged["quests"][0]["data"]["audioKo"], "그대로 듣는 문장")
        self.assertEqual(merged["quests"][0]["data"]["options"], ["정답", "장면 오답"])
        self.assertEqual(merged["grammarBlock"]["title"]["en"], "natural title")
        self.assertEqual(
            merged["grammarBlock"]["explanation"]["en"],
            "natural explanation",
        )

    def test_batch_10_quests_and_grammar_are_scene_and_level_specific(self) -> None:
        scenarios = json.loads(
            (SCRIPT_DIR / "drafts" / "c1_batch10_scenarios_a1_c2.json").read_text(
                encoding="utf-8"
            )
        )["scenarios"]
        banned_fillers = {
            "Alles ist bereits abgeschlossen.",
            "Everything is already finished.",
            "Der Termin wurde auf nächste Woche verschoben.",
            "The appointment was moved to next week.",
            "Es wird keine Nummer vergeben.",
            "No number will be issued.",
            "내일로 미뤄도 괜찮아요.",
            "이 일은 이미 끝났습니다.",
            "번호를 바꿔 주세요.",
        }
        explanations_by_level: dict[str, str] = {}

        for row in scenarios:
            explanation = row["grammarBlock"]["explanation"]
            previous = explanations_by_level.setdefault(row["level"], explanation["de"])
            self.assertEqual(previous, explanation["de"], row["id"])
            self.assertNotEqual(
                explanation["de"],
                "Mit dieser Form bittest du höflich oder nennst eine Bedingung.",
                row["id"],
            )

            serialized_quests = json.dumps(row["quests"], ensure_ascii=False)
            for filler in banned_fillers:
                self.assertNotIn(filler, serialized_quests, row["id"])

            hearing = next(quest for quest in row["quests"] if quest["type"] == "hoerverstehen")
            dialog_pairs = {(turn["de"], turn["en"]) for turn in row["dialog"]}
            for option in hearing["data"]["options"]:
                self.assertIn((option["de"], option["en"]), dialog_pairs, row["id"])

            gap = next(quest for quest in row["quests"] if quest["type"] == "luecken")
            scene_vocab = {item["korean"] for item in row["vocab"]}
            self.assertTrue(
                set(gap["data"]["options"][1:]) <= scene_vocab,
                row["id"],
            )
            for quest in row["quests"]:
                if quest["type"] == "satzBauen":
                    self.assertTrue(
                        set(quest["data"]["distractors"]) <= scene_vocab,
                        row["id"],
                    )

        self.assertEqual(set(explanations_by_level), set(builder.LEVELS))
        self.assertEqual(len(set(explanations_by_level.values())), len(builder.LEVELS))

    def test_batch_10_korean_has_no_latin_slug_or_object_particle_errors(self) -> None:
        from batch_10_scene_scripts import (
            GENERIC_SERVICE_SHELL,
            LATIN_IN_KO,
            SEED_KO_LEFTOVERS,
            SLANG_PASSWORD,
            TEMPLATE_LEFTOVERS,
            batchim_plus_reul,
            collect_korean_fields,
            frame_lines,
            render_scene,
            SEEDS,
        )

        scenarios = json.loads(
            (SCRIPT_DIR / "drafts" / "c1_batch10_scenarios_a1_c2.json").read_text(
                encoding="utf-8"
            )
        )["scenarios"]
        live = {row["id"]: row for row in scenario_store.load_scenarios()}
        self.assertEqual(len(scenarios), 174)
        for row in scenarios:
            ident = row["id"]
            live_row = live.get(ident)
            if live_row is not None:
                # Live routing and assessment structure can advance independently
                # of the authored draft. Applying the draft copy to the live row
                # must therefore be idempotent instead of replacing those fields.
                self.assertEqual(
                    builder._merge_humanized_scenario_copy(live_row, row),
                    live_row,
                    ident,
                )
                self.assertIsInstance(live_row.get("shelf"), str, ident)
                self.assertIsInstance(live_row.get("backdrop"), str, ident)
            else:
                self.assertTrue(
                    CANONICAL_SCENARIO_RUNTIME,
                    f"{ident} is unexpectedly absent from a non-canonical runtime",
                )
            for text in collect_korean_fields(row):
                self.assertFalse(
                    LATIN_IN_KO.search(text),
                    f"{ident} has Latin in Korean: {text}",
                )
                self.assertEqual(
                    batchim_plus_reul(text),
                    [],
                    f"{ident} has batchim+를: {text}",
                )
                for leftover in TEMPLATE_LEFTOVERS:
                    self.assertNotIn(leftover, text, ident)
                self.assertIsNone(
                    SLANG_PASSWORD.search(text),
                    f"{ident} uses slang 비번: {text}",
                )
                for leftover in SEED_KO_LEFTOVERS:
                    self.assertNotIn(leftover, text, f"{ident} leftover {leftover}: {text}")

    def test_batch_10_shell_lines_are_unique_per_scene(self) -> None:
        from batch_10_scene_scripts import (
            GENERIC_SERVICE_SHELL,
            HUMANIZER_SHELL_DE,
            HUMANIZER_SHELL_EN,
            HUMANIZER_SHELL_KO,
            SEEDS,
            frame_lines,
            render_scene,
        )

        catalog = {row[0]: (row[3], row[4], row[5]) for row in builder.scenario_catalog()}
        dialogs: dict[tuple[str, ...], str] = {}
        shells: dict[tuple[str, ...], str] = {}
        generic_hits = 0
        for ident, seed in SEEDS.items():
            title = catalog[ident]
            scene = render_scene(seed, ident=ident)
            dialog = scene["dialog"]
            shell = tuple(dialog[index]["ko"] for index in (0, 3, 4, 5, 7))
            full = tuple(line["ko"] for line in dialog)
            self.assertNotIn(full, dialogs, f"{ident} reuses dialog of {dialogs.get(full)}")
            dialogs[full] = ident
            # Whole-dialog uniqueness passes as soon as one authored line differs,
            # so it cannot see two scenes sharing all five shell lines. Check the
            # shell on its own — that is the part a generator flattens first.
            self.assertNotIn(shell, shells, f"{ident} reuses shell of {shells.get(shell)}")
            shells[shell] = ident
            if shell == GENERIC_SERVICE_SHELL:
                generic_hits += 1
            # Generated frame lines never paste the scene title. The authored
            # take/probe lines (3, 5) may of course name what the scene is about.
            for index in (0, 4, 7):
                self.assertNotIn(
                    title[0],
                    dialog[index]["ko"],
                    f"{ident} pastes its scene title into dialog line {index}",
                )
            lines = frame_lines(ident, seed)
            self.assertEqual(lines["open"][0], dialog[0]["ko"], ident)
            for slot, triple in lines.items():
                for leftover in HUMANIZER_SHELL_KO:
                    self.assertNotIn(leftover, triple[0], f"{ident} {slot} {triple[0]}")
                for leftover in HUMANIZER_SHELL_DE:
                    self.assertNotIn(leftover, triple[1], f"{ident} {slot} {triple[1]}")
                for leftover in HUMANIZER_SHELL_EN:
                    self.assertNotIn(leftover, triple[2], f"{ident} {slot} {triple[2]}")
            # The authored take (3) and probe (5) lines answer to the same copy
            # standard as the generated frame lines — they are spoken too, and
            # nothing else checks them.
            for index in (3, 5):
                spoken = dialog[index]
                for leftover in HUMANIZER_SHELL_KO:
                    self.assertNotIn(leftover, spoken["ko"], f"{ident} line {index}")
                for leftover in HUMANIZER_SHELL_DE:
                    self.assertNotIn(leftover, spoken["de"], f"{ident} line {index}")
                for leftover in HUMANIZER_SHELL_EN:
                    self.assertNotIn(leftover, spoken["en"], f"{ident} line {index}")
            for field in ("need", "ask", "wait"):
                spoken_en = seed[field][2]
                self.assertNotIn("Shall I", spoken_en, f"{ident} {field}")
                self.assertNotIn("I will ", spoken_en, f"{ident} {field}")
                self.assertNotIn("I am ", spoken_en, f"{ident} {field}")
                self.assertNotIn("in advance", spoken_en, f"{ident} {field}")
                self.assertNotIn("Bitte prüfen", seed[field][1], f"{ident} {field}")
        self.assertEqual(len(dialogs), 174)
        self.assertEqual(len(shells), 174)
        self.assertEqual(generic_hits, 0)


class Batch10ScenarioDraftTest(unittest.TestCase):
    def test_preview_adds_authored_scenarios_without_live_id_overlap(self) -> None:
        manifest = json.loads(BATCH_10_MANIFEST.read_text(encoding="utf-8"))
        self.assertEqual(manifest["status"], "merged")
        self.assertEqual(manifest["batch"], "10")
        scenarios = json.loads(
            (SCRIPT_DIR / "drafts" / "c1_batch10_scenarios_a1_c2.json").read_text(
                encoding="utf-8"
            )
        )["scenarios"]
        unused = json.loads(
            (SCRIPT_DIR / "drafts" / "c2_batch10_satz_unused_live.json").read_text(
                encoding="utf-8"
            )
        )["items"]
        self.assertEqual(len(scenarios), 174)
        self.assertEqual(manifest["recordCount"], 174 + len(unused))
        per_level = {level: 0 for level in builder.LEVELS}
        for row in scenarios:
            per_level[row["level"]] += 1
        self.assertEqual(per_level, {"a1": 45, "a2": 45, "b1": 32, "b2": 36, "c1": 8, "c2": 8})
        live_scenario_ids = {row["id"] for row in scenario_store.load_scenarios()}
        reserved = set(builder.RESERVED_SCENARIOS) | _json_ids(BATCH_06_SCENARIOS, "scenarios")
        draft_ids = {row["id"] for row in scenarios}
        self.assertFalse(draft_ids & reserved)
        if CANONICAL_SCENARIO_RUNTIME:
            # Batch 10 remains as immutable authored lineage. Its scenarios were
            # intentionally retired when canonical_120_v1 became the runtime.
            self.assertFalse(draft_ids & live_scenario_ids)
            return

        self.assertTrue(draft_ids <= live_scenario_ids)

        counts, amount = integrate(manifest_path=BATCH_10_MANIFEST, apply=False)
        self.assertEqual(amount, 174 + len(unused))
        self.assertEqual(counts["scenario"], len(live_scenario_ids))
        self.assertEqual(counts["satz"], len(_live_ids(LIVE_SATZ, "items")))

    def test_unused_live_satz_avoids_batch_09_and_live_ids(self) -> None:
        satz_10 = _json_ids(SCRIPT_DIR / "drafts" / "c2_batch10_satz_unused_live.json", "items")
        satz_09 = _json_ids(SCRIPT_DIR / "drafts" / "c2_batch09_satz_a1_c2.json", "items")
        live_satz = _live_ids(LIVE_SATZ, "items")
        self.assertTrue(satz_10)
        self.assertFalse(satz_10 & satz_09)
        self.assertTrue(satz_10 <= live_satz)
        self.assertFalse(satz_10 & _json_ids(BATCH_06_SATZ, "items"))


class SupersededFourXTrackTest(unittest.TestCase):
    def test_old_4x_manifests_are_marked_superseded(self) -> None:
        old_07 = json.loads((SCRIPT_DIR / "drafts" / "batch_07_4x_manifest.json").read_text(encoding="utf-8"))
        old_08 = json.loads((SCRIPT_DIR / "drafts" / "batch_08_4x_manifest.json").read_text(encoding="utf-8"))
        self.assertEqual(old_07["status"], "superseded")
        self.assertEqual(old_08["status"], "superseded")
        self.assertEqual(
            old_07["provenance"]["supersededBy"],
            "tools/content_factory/drafts/batch_09_4x_manifest.json",
        )
        self.assertEqual(
            old_08["provenance"]["supersededBy"],
            "tools/content_factory/drafts/batch_10_4x_manifest.json",
        )


if __name__ == "__main__":
    unittest.main()
