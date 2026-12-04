#!/usr/bin/env python3
"""Atomically promote an approved scenario batch into learner-facing assets.

Scenarios are not a target-local append: the scenario data (level shards),
curriculum graph, and audit inventory must move together. This tool stages
every change, validates the staged repository, then either writes all outputs
or restores the original bytes on failure. Backdrops ride along in each
record's `backdrop` field — no Dart edit is involved (spec §5.2).
"""

from __future__ import annotations

import argparse
import csv
from datetime import date
import json
import os
from pathlib import Path
import re
import shutil
import sys
import tempfile
import time
from typing import Any

import course_content_revisions
import scenario_store
from shelf_assignment import SHELF_BY_ID
from validate_content import ContentValidator, LOWER_LEVELS
from validate_promoted_batch import (
    _batch_field_revisions, _copy_revisions, _require_reviewed_copy_revision,
)


ROOT = Path(__file__).resolve().parents[2]
LOCALIZATION_CONTRACT = (
    "tools/content_factory/canonical_scenarios/"
    "dialogue_localization_contract_20261006.json"
)
NATIVE_USAGE_REGISTRY = (
    "tools/content_factory/canonical_scenarios/"
    "trilingual_native_usage_registry_20261006.json"
)
FUTURE_LOCALIZATION_BATCH_FLOOR = 39
# The December 3 edit changed only the German and English summary of this
# merged arc. Pin both complete records to preserve the original batch review.
CULTURE_ARC_REVISIONS = {
    "culture_in_everyday_use": (
        "33a063ab060b75b810e3006d670f4b8e907267df1f1337910571176210204d2f",
        "46bcc5ba886555e0d014bfff091524fce5bb525fbdb22effc286058695aacc5a",
    ),
}
DEFAULT_MANIFEST = Path("tools/content_factory/drafts/batch_04_manifest.json")
REVIEW_HEADER = ["id", "level", "ko", "de", "en", "field_notes", "상태", "jin_memo"]
APPROVED = frozenset(("approved", "ok"))
MANIFEST_STATUSES = frozenset(("review_only_draft", "approved", "merged"))
SCENE_KEYS = frozenset(
    (
        "airport",
        "bank",
        "cafe",
        "convenience",
        "directions",
        "home",
        "hotel",
        "market",
        "office",
        "pharmacy",
        "restaurant",
        "salon",
        "station",
        "taxi",
    )
)
ARTIFACTS = {
    # 시나리오는 레벨 샤드 6 개라 대상 파일이 하나가 아니다.  파일명 자리는
    # None 이고 실제 대상은 레코드의 level 에서 _shard_slices() 가 정한다.
    "scenario": (None, "scenarios", (("title", "ko"), ("title", "de"), ("title", "en"))),
    "smalltalk": ("smalltalk.json", "phrases", (("ko",), ("de",), ("en",))),
    "cloze": ("cloze.json", "items", (("fullKo",), ("de",), ("en",))),
    "satz": ("satz_sentences.json", "items", (("targetKo",), ("promptDe",), ("promptEn",))),
    "pronunciation": ("pronunciation_phrases.json", "phrases", (("ko",), ("de",), ("en",))),
}


class ScenarioIntegrationError(ValueError):
    """Raised when an approved scenario batch cannot be promoted safely."""


# 승격 뒤 live 학습 그래프가 관리하는 메타데이터. 승인 당시 동결된 draft의
# 문장·ID·정답은 그대로 비교하되, 코스 재배선은 별도 정본에서 검증한다.
LIVE_GRAPH_FIELDS = frozenset(("shelf", "backdrop", "courseUnitId", "conceptIds"))


def without_migration_fields(record: Any) -> Any:
    if isinstance(record, dict):
        return {
            key: without_migration_fields(value)
            for key, value in record.items()
            if key not in LIVE_GRAPH_FIELDS
        }
    if isinstance(record, list):
        return [without_migration_fields(value) for value in record]
    return record


def _shard_slices(kind: str, records: list[Any]) -> list[tuple[str, list[Any]]]:
    """(대상 파일명, 그 파일에 들어갈 레코드) 쌍.

    시나리오만 레벨 샤드로 갈린다 — 한 배치가 여러 레벨을 담을 수 있으므로
    대상은 배치가 아니라 **레코드마다** 결정된다.  나머지 종류는 파일이 하나다.
    """

    if kind != "scenario":
        return [(ARTIFACTS[kind][0], list(records))]
    grouped: dict[str, list[Any]] = {}
    for record in records:
        grouped.setdefault(scenario_store.target_shard(record), []).append(record)
    return sorted(grouped.items())


def _under_root(root: Path, raw: str) -> Path:
    if not isinstance(raw, str) or not raw.strip():
        raise ScenarioIntegrationError("scenario-batch path must be a nonempty repository-relative string")
    path = (root / raw).resolve()
    try:
        path.relative_to(root.resolve())
    except ValueError as error:
        raise ScenarioIntegrationError(f"scenario-batch path escapes repository: {raw}") from error
    return path


def _read_json(path: Path) -> dict[str, Any]:
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        raise ScenarioIntegrationError(f"cannot read {path}: {error}") from error
    if not isinstance(value, dict):
        raise ScenarioIntegrationError(f"{path}: root must be an object")
    return value




def _stage_validator_dependencies(root: Path, stage: Path) -> None:
    """Mirror canonical governance inputs required by ContentValidator.

    Scenario staging historically copied only assets/data plus the audit
    manifest. The 2026-10-06 authoring/localization gates deliberately validate
    canonical contracts, the native-usage registry, taxonomy and coverage
    ledger too. Copy those read-only governance inputs into the temporary stage
    so preview/apply validates the same policy as the real checkout.
    """

    required = (
        "tools/content_factory/canonical_scenarios/dialogue_authoring_contract_20261006.json",
        "tools/content_factory/canonical_scenarios/dialogue_localization_contract_20261006.json",
        "tools/content_factory/canonical_scenarios/trilingual_native_usage_registry_20261006.json",
        "tools/content_factory/cefr_matrix/taxonomy.json",
        "tools/content_factory/review/trilingual_content_topic_coverage_20261006.json",
    )
    # Legacy transaction fixtures and grandfathered batches intentionally use
    # minimal temporary repos. Real batch 39+ promotion is already fail-closed
    # in _validate_native_usage_promotion_gate before staging, so a missing
    # governance bundle here means this is a legacy/test root and staging must
    # preserve the pre-governance transaction behavior.
    if any(not (root / relative).is_file() for relative in required):
        return

    for relative in required:
        source = root / relative
        target = stage / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target)

    # The dialogue-authoring validator intentionally requires evidence that at
    # least one governed scene-first artifact exists. Copy only governed JSON
    # drafts, not the entire research tree.
    source_drafts = root / "tools" / "content_factory" / "drafts"
    target_drafts = stage / "tools" / "content_factory" / "drafts"
    governed = 0
    if source_drafts.is_dir():
        for source in source_drafts.glob("*.json"):
            try:
                payload = json.loads(source.read_text(encoding="utf-8"))
            except (OSError, json.JSONDecodeError):
                continue
            if not isinstance(payload, dict):
                continue
            purpose = str(payload.get("purpose", ""))
            if (
                payload.get("status") == "review_only_scene_first"
                or purpose.startswith(
                    "Pre-script authoring contract for persona-led culture scenes"
                )
            ):
                target_drafts.mkdir(parents=True, exist_ok=True)
                shutil.copy2(source, target_drafts / source.name)
                governed += 1
    if governed == 0:
        raise ScenarioIntegrationError(
            "no governed persona dialogue authoring artifact available for staged validation"
        )

def _validate_native_usage_promotion_gate(
    root: Path,
    manifest_path: Path,
    manifest: dict[str, Any],
    batch_number: int,
) -> None:
    """Require 32-topic native-usage coverage for future live promotions.

    Batches 1-38 are legacy-grandfathered. Batch 39+ must explicitly declare
    the canonical localization contract and every native-usage topic it
    depends on; every declared KO/EN/DE profile must already be deep-pass
    complete.
    """

    if batch_number < FUTURE_LOCALIZATION_BATCH_FLOOR:
        return

    contract_path = _under_root(root, LOCALIZATION_CONTRACT)
    registry_path = _under_root(root, NATIVE_USAGE_REGISTRY)
    contract = _read_json(contract_path)
    registry = _read_json(registry_path)

    policy = contract.get("promotionPolicy")
    gate = contract.get("nativeUsageGate")
    if not isinstance(policy, dict) or not isinstance(gate, dict):
        raise ScenarioIntegrationError(
            f"{contract_path}: localization promotion/native-usage gate is malformed"
        )
    floor = policy.get("futureScenarioBatchFloor")
    if not isinstance(floor, int):
        raise ScenarioIntegrationError(
            f"{contract_path}: futureScenarioBatchFloor must be an integer"
        )
    if floor != FUTURE_LOCALIZATION_BATCH_FLOOR:
        raise ScenarioIntegrationError(
            f"{contract_path}: futureScenarioBatchFloor must stay "
            f"{FUTURE_LOCALIZATION_BATCH_FLOOR}"
        )

    expected_contract = policy.get("localizationContractValue")
    if manifest.get("localizationContract") != expected_contract:
        raise ScenarioIntegrationError(
            f"{manifest_path}: batch {batch_number}+ promotion must reference "
            f"{expected_contract}"
        )

    raw_topic_ids = manifest.get("nativeUsageTopicIds")
    if (
        not isinstance(raw_topic_ids, list)
        or not raw_topic_ids
        or any(not isinstance(item, str) or not item.strip() for item in raw_topic_ids)
    ):
        raise ScenarioIntegrationError(
            f"{manifest_path}: batch {batch_number}+ promotion needs nonempty "
            "nativeUsageTopicIds"
        )
    topic_ids = [item.strip() for item in raw_topic_ids]
    if len(topic_ids) != len(set(topic_ids)):
        raise ScenarioIntegrationError(
            f"{manifest_path}: nativeUsageTopicIds must be unique"
        )

    topics = registry.get("topics")
    if not isinstance(topics, list):
        raise ScenarioIntegrationError(
            f"{registry_path}: topics must be an array"
        )
    by_id = {
        row.get("topicId"): row
        for row in topics
        if isinstance(row, dict) and isinstance(row.get("topicId"), str)
    }
    unknown = sorted(set(topic_ids) - set(by_id))
    if unknown:
        raise ScenarioIntegrationError(
            f"{manifest_path}: unknown nativeUsageTopicIds: {unknown}"
        )

    required_languages = gate.get("requiredLanguages")
    required_status = gate.get("requiredProfileStatus")
    if required_languages != ["ko", "en", "de"] or required_status != "deep_pass_complete":
        raise ScenarioIntegrationError(
            f"{contract_path}: nativeUsageGate language/status contract drifted"
        )

    failures: list[str] = []
    for topic_id in topic_ids:
        topic = by_id[topic_id]
        cross = topic.get("crossLanguage")
        if not isinstance(cross, dict):
            failures.append(f"{topic_id}: missing crossLanguage")
        else:
            if gate.get("requireCategoryShiftRisks") and not cross.get(
                "categoryShiftRisks"
            ):
                failures.append(f"{topic_id}: categoryShiftRisks empty")
            if gate.get("requirePedagogicalAlignmentNotes") and not cross.get(
                "pedagogicalAlignmentNotes"
            ):
                failures.append(f"{topic_id}: pedagogicalAlignmentNotes empty")

        for lang in required_languages:
            profile = topic.get(lang)
            if not isinstance(profile, dict):
                failures.append(f"{topic_id}/{lang}: profile missing")
                continue
            if profile.get("nativeUsageProfileStatus") != required_status:
                failures.append(
                    f"{topic_id}/{lang}: expected {required_status}, got "
                    f"{profile.get('nativeUsageProfileStatus')!r}"
                )
            if gate.get("requireTranslationeseWarningsPerLanguage") and not profile.get(
                "avoidTranslationese"
            ):
                failures.append(f"{topic_id}/{lang}: translationese warning missing")
            if gate.get("requireResearchDatePerLanguage") and not profile.get(
                "researchDate"
            ):
                failures.append(f"{topic_id}/{lang}: researchDate missing")
            if (
                gate.get("requireAuthoritativeTermCheckWhenTopicRequiresIt")
                and topic.get("requiresAuthoritativeTermCheckForDeepPass")
                and not profile.get("authoritativeTermChecks")
            ):
                failures.append(
                    f"{topic_id}/{lang}: authoritative term check missing"
                )

    if failures:
        raise ScenarioIntegrationError(
            f"{manifest_path}: native-usage promotion gate failed: "
            + "; ".join(failures[:12])
        )


def _json_text(value: Any) -> str:
    return json.dumps(value, ensure_ascii=False, indent=2) + "\n"


def _read_review(path: Path) -> list[dict[str, str]]:
    try:
        with path.open(encoding="utf-8-sig", newline="") as handle:
            reader = csv.DictReader(handle)
            if list(reader.fieldnames or []) != REVIEW_HEADER:
                raise ScenarioIntegrationError(f"{path}: review header must exactly match the common ledger schema")
            rows = list(reader)
    except (OSError, csv.Error) as error:
        raise ScenarioIntegrationError(f"cannot read {path}: {error}") from error
    if any(None in row for row in rows):
        raise ScenarioIntegrationError(f"{path}: malformed review CSV row")
    return rows


def _review_status_is_known(raw: str) -> bool:
    status = raw.strip().casefold()
    return status in APPROVED | {"draft", "no", "rejected"} or status.startswith("fix:")


def _project(record: dict[str, Any], path: tuple[str, ...], label: str) -> str:
    value: Any = record
    for key in path:
        if not isinstance(value, dict):
            raise ScenarioIntegrationError(f"{label}: cannot project {'.'.join(path)}")
        value = value.get(key)
    if not isinstance(value, str) or not value.strip():
        raise ScenarioIntegrationError(f"{label}: {'.'.join(path)} must be a nonempty string")
    return value.strip()


def _validate_bundle(
    root: Path,
    relative_manifest: Path,
    *,
    require_approved: bool,
) -> tuple[
    Path,
    dict[str, Any],
    dict[str, list[dict[str, Any]]],
    dict[str, str],
]:
    manifest_path = _under_root(root, str(relative_manifest))
    manifest = _read_json(manifest_path)
    batch = manifest.get("batch")
    if manifest.get("version") != 1 or not isinstance(batch, str) or not re.fullmatch(r"\d{2,}", batch):
        raise ScenarioIntegrationError(f"{manifest_path}: expected a numeric batch manifest version 1")
    manifest_status = manifest.get("status")
    if manifest_status not in MANIFEST_STATUSES:
        raise ScenarioIntegrationError(f"{manifest_path}: unknown scenario manifest status")
    if require_approved and manifest_status not in {"approved", "merged"}:
        raise ScenarioIntegrationError(f"{manifest_path}: status must be approved before promotion")
    if require_approved:
        _validate_native_usage_promotion_gate(
            root,
            manifest_path,
            manifest,
            int(batch),
        )
    artifacts = manifest.get("artifacts")
    if not isinstance(artifacts, list) or not artifacts or any(not isinstance(item, dict) for item in artifacts):
        raise ScenarioIntegrationError(f"{manifest_path}: artifacts must be a nonempty array of objects")
    entries = {str(item.get("kind") or ""): item for item in artifacts}
    if len(entries) != len(artifacts) or "scenario" not in entries or not set(entries).issubset(ARTIFACTS):
        raise ScenarioIntegrationError(f"{manifest_path}: needs one scenario artifact and only supported companion games")

    records_by_kind: dict[str, list[dict[str, Any]]] = {}
    total = 0
    for kind, artifact in entries.items():
        _, collection, projections = ARTIFACTS[kind]
        if artifact.get("collection") not in (None, collection):
            raise ScenarioIntegrationError(f"{manifest_path}: {kind} collection disagrees with its schema")
        draft_path = _under_root(root, artifact.get("draft"))
        review_path = _under_root(root, artifact.get("review"))
        draft = _read_json(draft_path)
        records = draft.get(collection)
        if not isinstance(records, list) or not records or any(not isinstance(item, dict) for item in records):
            raise ScenarioIntegrationError(f"{draft_path}: {collection} must be a nonempty array of objects")
        if artifact.get("count") != len(records):
            raise ScenarioIntegrationError(f"{manifest_path}: {kind} record count disagrees with its draft")
        ids: list[str] = []
        levels: dict[str, int] = {}
        for record in records:
            ident = record.get("id")
            level = record.get("level")
            if not isinstance(ident, str) or not ident or not isinstance(level, str) or level not in LOWER_LEVELS:
                raise ScenarioIntegrationError(f"{draft_path}: every record needs an id and A1-C2 lowercase level")
            ids.append(ident)
            levels[level] = levels.get(level, 0) + 1
        if len(ids) != len(set(ids)):
            raise ScenarioIntegrationError(f"{draft_path}: duplicate {kind} ID")
        if artifact.get("levels") != levels:
            raise ScenarioIntegrationError(f"{manifest_path}: {kind} level counts disagree with draft")
        review_rows = _read_review(review_path)
        if len(review_rows) != len(records) or [row.get("id") for row in review_rows] != ids:
            raise ScenarioIntegrationError(f"{review_path}: IDs and order must exactly match draft")
        for record, row in zip(records, review_rows):
            ident = str(record["id"])
            if row.get("level") != str(record["level"]).upper():
                raise ScenarioIntegrationError(f"{review_path}: {ident} level disagrees with draft")
            for review_key, projection in zip(("ko", "de", "en"), projections):
                if row.get(review_key) != _project(record, projection, f"{draft_path}:{ident}"):
                    raise ScenarioIntegrationError(f"{review_path}: {ident} {review_key} disagrees with draft projection")
            review_status = (row.get("상태") or "").strip().casefold()
            if not _review_status_is_known(review_status):
                raise ScenarioIntegrationError(f"{review_path}: {ident} has an unknown review status")
            approval_required = require_approved or manifest_status in {"approved", "merged"}
            if approval_required and review_status not in APPROVED:
                raise ScenarioIntegrationError(f"{review_path}: {ident} is not approved")
        records_by_kind[kind] = records
        total += len(records)
    if manifest.get("recordCount") != total:
        raise ScenarioIntegrationError(f"{manifest_path}: recordCount disagrees with all artifact drafts")

    scenarios = records_by_kind["scenario"]
    scenario_ids = [str(record["id"]) for record in scenarios]
    quests = [
        quest
        for record in scenarios
        for quest in (record.get("quests") if isinstance(record.get("quests"), list) else [])
    ]
    if manifest.get("questCount") != len(quests):
        raise ScenarioIntegrationError(f"{manifest_path}: quest count disagrees with draft")
    quest_ids: list[str] = []
    for quest in quests:
        if not isinstance(quest, dict) or not isinstance(quest.get("id"), str) or not quest["id"].strip():
            raise ScenarioIntegrationError(f"{manifest_path}: counted quests need stable nonempty IDs")
        quest_ids.append(quest["id"])
    if len(quest_ids) != len(set(quest_ids)):
        raise ScenarioIntegrationError(f"{manifest_path}: duplicate scenario quest ID")

    links = manifest.get("contentLinks")
    if not isinstance(links, list) or len(links) != len(scenarios):
        raise ScenarioIntegrationError(f"{manifest_path}: needs one curriculum content link per scenario")
    link_ids = [item.get("contentId") for item in links if isinstance(item, dict)]
    if link_ids != scenario_ids:
        raise ScenarioIntegrationError(f"{manifest_path}: curriculum links must match scenario draft order")
    backdrops = manifest.get("backdrops")
    if not isinstance(backdrops, dict) or set(backdrops) != set(scenario_ids):
        raise ScenarioIntegrationError(f"{manifest_path}: backdrop map must cover every scenario exactly once")
    if any(value not in SCENE_KEYS for value in backdrops.values()):
        raise ScenarioIntegrationError(f"{manifest_path}: backdrop uses an unknown existing scene category")
    # shelf 는 매니페스트가 아니라 shelf_assignment.ASSIGNMENT 가 정본이다 —
    # 한 시나리오가 어느 칸에 서는지는 배치의 성질이 아니라 서재 전체의 성질이라
    # 배치마다 따로 적으면 두 표가 갈라진다.  validate_content 가 live 전수에
    # shelf 를 요구하므로(§356) 여기서 못 채우면 승격 자체가 불가능하다.
    #
    # **승격할 때만** 막는다.  초안 미리보기와 검수 패킷 렌더는 아직 칸이 정해지지
    # 않은 배치에도 돌아야 한다 — 칸 배정은 Jin 이 초안을 읽고 나서 하는 결정이다.
    if require_approved:
        unshelved = sorted(ident for ident in scenario_ids if ident not in SHELF_BY_ID)
        if unshelved:
            raise ScenarioIntegrationError(
                f"{manifest_path}: {len(unshelved)} scenarios have no shelf — add them "
                f"to shelf_assignment.ASSIGNMENT first: {unshelved[:5]}"
            )
    return manifest_path, manifest, records_by_kind, {key: str(value) for key, value in backdrops.items()}


def _validate_batch(
    root: Path,
    relative_manifest: Path,
    *,
    require_approved: bool,
) -> tuple[Path, dict[str, Any], list[dict[str, Any]], dict[str, str]]:
    manifest_path, manifest, records_by_kind, backdrops = _validate_bundle(
        root,
        relative_manifest,
        require_approved=require_approved,
    )
    return manifest_path, manifest, records_by_kind["scenario"], backdrops


def _replace_with_retry(source: Path, target: Path) -> None:
    """Replace one staged file, tolerating only brief Windows file locks."""

    attempts = 6
    for attempt in range(attempts):
        try:
            os.replace(source, target)
            return
        except PermissionError:
            if attempt == attempts - 1:
                raise
            time.sleep(0.05 * (attempt + 1))


def _fsync_overwrite(path: Path, data: bytes) -> None:
    """Overwrite staged bytes when Windows permanently blocks rename.

    The caller must already have staged and validated the complete transaction
    and must opt in explicitly. Some Windows editors/watchers open JSON without
    FILE_SHARE_DELETE, which permits ordinary writes but makes os.replace fail
    with WinError 5 for as long as the watcher stays open. The transaction
    keeps exact original bytes and uses the same fsynced fallback for rollback
    before reporting failure.
    """

    with path.open("wb") as handle:
        handle.write(data)
        handle.flush()
        os.fsync(handle.fileno())


def _atomic_write(
    path: Path,
    text: str,
    *,
    allow_in_place_fallback: bool = False,
) -> None:
    temporary = path.with_name(f".{path.name}.scenario-integration.tmp")
    try:
        temporary.write_text(text, encoding="utf-8")
        try:
            _replace_with_retry(temporary, path)
        except PermissionError:
            if not allow_in_place_fallback:
                raise
            _fsync_overwrite(path, temporary.read_bytes())
    finally:
        if temporary.exists():
            temporary.unlink()


def _atomic_restore(
    path: Path,
    data: bytes,
    *,
    allow_in_place_fallback: bool = False,
) -> None:
    """Restore exact pre-transaction bytes, including Windows newlines."""

    temporary = path.with_name(f".{path.name}.scenario-integration.tmp")
    try:
        temporary.write_bytes(data)
        try:
            _replace_with_retry(temporary, path)
        except PermissionError:
            if not allow_in_place_fallback:
                raise
            _fsync_overwrite(path, data)
    finally:
        if temporary.exists():
            temporary.unlink()


def _refresh_meta(root: dict[str, Any], collection: str) -> None:
    meta = root.get("meta")
    items = root.get(collection)
    if not isinstance(meta, dict) or not isinstance(items, list):
        return
    per_level = {level: 0 for level in LOWER_LEVELS}
    for item in items:
        if isinstance(item, dict) and item.get("level") in per_level:
            per_level[str(item["level"])] += 1
    meta["total"] = len(items)
    meta["perLevel"] = {
        level: per_level[level]
        for level in ("a1", "a2", "b1", "b2", "c1", "c2")
    }


def _stage_listening(root: Path, data: Path, manifest: dict[str, Any],
                     scenes: list[dict[str, Any]]) -> bool:
    """Append exact authored lessons in the same scenario transaction."""
    if not manifest.get('listeningDraft'):
        return False
    tool_path = str(ROOT / 'tool')
    if tool_path not in sys.path:
        sys.path.append(tool_path)
    from author_listening_lessons import apply_listening_revisions, listening_revisions
    from validate_listening_lessons import validate_records

    draft = _read_json(_under_root(root, manifest['listeningDraft']))
    sources = {
        str(s['id']): {**s, 'shelf': SHELF_BY_ID.get(str(s['id']), s.get('shelf'))}
        for s in scenes
    }
    try:
        validate_records(draft, sources)
    except (AssertionError, KeyError, TypeError) as error:
        raise ScenarioIntegrationError(f'authored listening draft is invalid: {error}') from error
    target = data / 'listening_lessons.json'
    live = _read_json(target)
    additions = draft['lessons']
    live_by_id = {l['id']: l for l in live['lessons']}
    new_ids = {l['id'] for l in additions}
    overlap = new_ids & live_by_id.keys()
    if overlap:
        if overlap != new_ids or manifest.get('status') != 'merged':
            raise ScenarioIntegrationError('listening draft duplicates a live ID')
        corrections = listening_revisions()
        if any(live_by_id[lesson['id']] != apply_listening_revisions(lesson, corrections)
               for lesson in additions):
            raise ScenarioIntegrationError('merged listening lesson differs from its reviewed draft')
    else:
        if manifest.get('status') == 'merged':
            raise ScenarioIntegrationError('merged batch is missing live listening lessons')
        live['lessons'] = [*live['lessons'], *additions]
        target.write_text(_json_text(live), encoding='utf-8')
    return True

def _stage_culture_links(
    root: Path,
    data: Path,
    manifest: dict[str, Any],
    scenes: list[dict[str, Any]],
) -> bool:
    """Stage reviewed scenario -> CulturalGlossary links with the scenario batch.

    Culture links are optional presentation metadata. They are promoted in the
    same transaction as their scenarios so a live registry can never point at a
    scenario that failed to ship. They do not alter mastery or reward state.
    """

    raw_path = manifest.get("cultureLinksDraft")
    if not raw_path:
        return False
    draft = _read_json(_under_root(root, raw_path))
    if draft.get("schemaVersion") != 1:
        raise ScenarioIntegrationError("culture-links draft must use schemaVersion 1")
    additions = draft.get("links")
    if not isinstance(additions, list) or any(not isinstance(item, dict) for item in additions):
        raise ScenarioIntegrationError("culture-links draft links must be an array of objects")
    if manifest.get("cultureLinkCount") != len(additions):
        raise ScenarioIntegrationError("culture link count disagrees with draft")

    scene_ids = [str(scene["id"]) for scene in scenes]
    link_ids = [str(item.get("scenarioId") or "") for item in additions]
    if link_ids != scene_ids:
        raise ScenarioIntegrationError(
            "culture links must cover scenario draft IDs exactly and in the same order"
        )

    glossary = _read_json(root / "docs" / "data" / "cultural_glossary.json")
    entries = glossary.get("entries")
    if not isinstance(entries, list):
        raise ScenarioIntegrationError("cultural glossary entries must be an array")
    known_terms = {
        str(item.get("termId") or "")
        for item in entries
        if isinstance(item, dict) and item.get("termId")
    }
    for item in additions:
        term_ids = item.get("termIds")
        if (
            not isinstance(term_ids, list)
            or not term_ids
            or any(not isinstance(term, str) or not term.strip() for term in term_ids)
            or len(set(term_ids)) != len(term_ids)
        ):
            raise ScenarioIntegrationError(
                f"culture link {item.get('scenarioId')} needs unique nonempty termIds"
            )
        unknown = sorted(set(term_ids) - known_terms)
        if unknown:
            raise ScenarioIntegrationError(
                f"culture link {item.get('scenarioId')} uses unknown terms: {unknown}"
            )

    target = data / "scenario_culture_links.json"
    live = _read_json(target)
    if live.get("schemaVersion") != 1 or not isinstance(live.get("links"), list):
        raise ScenarioIntegrationError("live scenario culture links use an unsupported schema")
    live_links = live["links"]
    if any(not isinstance(item, dict) for item in live_links):
        raise ScenarioIntegrationError("live scenario culture links must be objects")
    live_by_id = {str(item.get("scenarioId") or ""): item for item in live_links}
    batch_ids = set(scene_ids)
    overlap = set(live_by_id) & batch_ids
    if overlap:
        if overlap != batch_ids or manifest.get("status") != "merged":
            raise ScenarioIntegrationError("culture-links draft duplicates a live scenario link")
        if any(live_by_id[item["scenarioId"]] != item for item in additions):
            raise ScenarioIntegrationError(
                "merged culture-link payload no longer matches its reviewed draft"
            )
        return True
    if manifest.get("status") == "merged":
        raise ScenarioIntegrationError("merged batch is missing live culture links")

    live["links"] = [*live_links, *additions]
    target.write_text(_json_text(live), encoding="utf-8")
    return True


def _stage_culture_story_arcs(
    root: Path,
    data: Path,
    manifest: dict[str, Any],
) -> bool:
    """Stage reviewed culture-story grouping metadata with its scenario batch.

    Story arcs are read-only projections. They may group newly promoted
    scenarios with already-live scenarios, but every step must resolve through
    the staged scenario-culture registry and may only reference terms actually
    linked to that scenario. This keeps review-only IDs out of learner-facing
    assets and gives scenario/culture/arc promotion one rollback boundary.
    """

    raw_path = manifest.get("cultureStoryArcsDraft")
    if not raw_path:
        return False

    draft = _read_json(_under_root(root, raw_path))
    if draft.get("schemaVersion") != 1:
        raise ScenarioIntegrationError(
            "culture-story-arcs draft must use schemaVersion 1"
        )
    if draft.get("status") not in {"review_only", "merged"}:
        raise ScenarioIntegrationError(
            "culture-story-arcs draft must declare review_only or merged status"
        )
    additions = draft.get("arcs")
    if not isinstance(additions, list) or any(
        not isinstance(item, dict) for item in additions
    ):
        raise ScenarioIntegrationError(
            "culture-story-arcs draft arcs must be an array of objects"
        )

    arc_ids = [str(item.get("arcId") or "") for item in additions]
    if any(not arc_id for arc_id in arc_ids) or len(set(arc_ids)) != len(arc_ids):
        raise ScenarioIntegrationError(
            "culture-story-arcs draft needs unique nonempty arcId values"
        )

    staged_links = _read_json(data / "scenario_culture_links.json")
    raw_links = staged_links.get("links")
    if not isinstance(raw_links, list) or any(
        not isinstance(item, dict) for item in raw_links
    ):
        raise ScenarioIntegrationError(
            "staged scenario culture links must be an array of objects"
        )
    terms_by_scenario = {
        str(item.get("scenarioId") or ""): {
            str(term)
            for term in item.get("termIds", [])
            if isinstance(term, str) and term
        }
        for item in raw_links
    }

    for arc in additions:
        arc_id = str(arc.get("arcId") or "")
        if arc.get("progressMode") != "derived_read_only":
            raise ScenarioIntegrationError(
                f"culture story arc {arc_id} must use derived_read_only progress"
            )
        for field in ("title", "summary"):
            localized = arc.get(field)
            if not isinstance(localized, dict) or any(
                not isinstance(localized.get(language), str)
                or not localized[language].strip()
                for language in ("ko", "de", "en")
            ):
                raise ScenarioIntegrationError(
                    f"culture story arc {arc_id} needs nonempty KO/DE/EN {field}"
                )
        steps = arc.get("steps")
        if not isinstance(steps, list) or not steps or any(
            not isinstance(step, dict) for step in steps
        ):
            raise ScenarioIntegrationError(
                f"culture story arc {arc_id} needs at least one step"
            )
        seen_scenarios: set[str] = set()
        for step in steps:
            scenario_id = str(step.get("scenarioId") or "")
            if not scenario_id or scenario_id in seen_scenarios:
                raise ScenarioIntegrationError(
                    f"culture story arc {arc_id} needs unique nonempty scenario steps"
                )
            seen_scenarios.add(scenario_id)
            if scenario_id not in terms_by_scenario:
                raise ScenarioIntegrationError(
                    f"culture story arc {arc_id} references non-live scenario "
                    f"{scenario_id}"
                )
            persona_ids = step.get("personaIds")
            if (
                not isinstance(persona_ids, list)
                or not persona_ids
                or any(
                    not isinstance(persona, str) or not persona.strip()
                    for persona in persona_ids
                )
                or len(set(persona_ids)) != len(persona_ids)
            ):
                raise ScenarioIntegrationError(
                    f"culture story arc {arc_id}/{scenario_id} needs unique "
                    "nonempty personaIds"
                )
            term_ids = step.get("termIds")
            if (
                not isinstance(term_ids, list)
                or not term_ids
                or any(
                    not isinstance(term, str) or not term.strip()
                    for term in term_ids
                )
                or len(set(term_ids)) != len(term_ids)
            ):
                raise ScenarioIntegrationError(
                    f"culture story arc {arc_id}/{scenario_id} needs unique "
                    "nonempty termIds"
                )
            missing_terms = sorted(set(term_ids) - terms_by_scenario[scenario_id])
            if missing_terms:
                raise ScenarioIntegrationError(
                    f"culture story arc {arc_id}/{scenario_id} references terms "
                    f"not linked to that scenario: {missing_terms}"
                )

    target = data / "culture_story_arcs.json"
    live = _read_json(target)
    if live.get("schemaVersion") != 1 or not isinstance(live.get("arcs"), list):
        raise ScenarioIntegrationError(
            "live culture story arcs use an unsupported schema"
        )
    live_arcs = live["arcs"]
    if any(not isinstance(item, dict) for item in live_arcs):
        raise ScenarioIntegrationError("live culture story arcs must be objects")
    live_by_id = {str(item.get("arcId") or ""): item for item in live_arcs}
    overlap = set(live_by_id) & set(arc_ids)
    if overlap:
        if overlap != set(arc_ids) or manifest.get("status") != "merged":
            raise ScenarioIntegrationError(
                "culture-story-arcs draft duplicates a live arc"
            )
        for item in additions:
            arc_id = item["arcId"]
            published = live_by_id[arc_id]
            revision = CULTURE_ARC_REVISIONS.get(arc_id)
            if revision is None:
                matches = item == published
            else:
                matches = (
                    course_content_revisions.fingerprint(item),
                    course_content_revisions.fingerprint(published),
                ) == revision
            if not matches:
                raise ScenarioIntegrationError(
                    f"merged culture-story arc {arc_id} no longer matches its reviewed draft"
                )
        return True
    if manifest.get("status") == "merged":
        raise ScenarioIntegrationError(
            "merged batch is missing live culture story arcs"
        )

    live["arcs"] = [*live_arcs, *additions]
    target.write_text(_json_text(live), encoding="utf-8")
    return True


def integrate(*, root: Path = ROOT, manifest_path: Path = DEFAULT_MANIFEST, apply: bool) -> tuple[dict[str, int], int]:
    root = root.resolve()
    manifest_path, manifest, records_by_kind, backdrops = _validate_bundle(
        root,
        manifest_path,
        require_approved=apply,
    )
    revisions = _copy_revisions(root=root, manifest_path=manifest_path)
    batch_revisions = _batch_field_revisions(root=root)
    course_revisions = (
        course_content_revisions.read(root) if manifest.get("status") == "merged" else {}
    )
    used_revisions: set[tuple[str, str]] = set()
    with tempfile.TemporaryDirectory(prefix="scenario-batch-integration-") as directory:
        stage = Path(directory) / "repo"
        shutil.copytree(root / "assets" / "data", stage / "assets" / "data")
        mirror_source = root / "functions" / "analyze_korean_text" / "grammar_patterns.json"
        mirror_target = stage / "functions" / "analyze_korean_text" / "grammar_patterns.json"
        mirror_target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(mirror_source, mirror_target)
        # F6 (2026-09-01): content_audit_manifest.json은 번들 제외를 위해
        # assets/data/ 밖 tools/content_factory/ 로 옮겼다 — 스테이징
        # 트리에도 그 위치대로 복제한다.
        stage_manifest_dir = stage / "tools" / "content_factory"
        stage_manifest_dir.mkdir(parents=True, exist_ok=True)
        stage_manifest_path = stage_manifest_dir / "content_audit_manifest.json"
        shutil.copy2(
            root / "tools" / "content_factory" / "content_audit_manifest.json",
            stage_manifest_path,
        )
        _stage_validator_dependencies(root, stage)
        data = stage / "assets" / "data"
        already_merged = False
        for kind, records in records_by_kind.items():
            _, collection, _ = ARTIFACTS[kind]
            if kind == "scenario":
                # 2026-08-17 이전에는 이 값이 Dart const map 으로 갔다. 이제는
                # 레코드 자체에 실린다 — 신규 시나리오의 Dart 수정은 0 회다.
                # shelf 도 같이 실어야 한다: 마이그레이션(migrate_shelf_backdrop)이
                # live 264 에만 소급 부여했고 이 경로는 빠져 있어서, 08-17 이후
                # 어떤 배치도 승격되지 못했다(2026-08-18 확인).
                # 칸을 모르는 레코드는 필드를 비운 채 스테이징으로 보낸다 —
                # 승격 경로는 위 _validate_bundle(require_approved=True) 이 이미
                # 막았고, 미리보기에서는 스테이징된 validate_content 가 같은 결손을
                # 제 문구로 보고하는 편이 낫다.
                records = [
                    {
                        **record,
                        **(
                            {"shelf": SHELF_BY_ID[str(record["id"])]}
                            if str(record["id"]) in SHELF_BY_ID
                            else {}
                        ),
                        "backdrop": backdrops[str(record["id"])],
                    }
                    for record in records
                ]
            for target_name, shard_records in _shard_slices(kind, records):
                target_path = data / target_name
                target_root = _read_json(target_path)
                live_records = target_root.get(collection)
                if not isinstance(live_records, list) or any(not isinstance(item, dict) for item in live_records):
                    raise ScenarioIntegrationError(f"live {target_name} must contain an array of objects")
                live_by_id = {str(item.get("id") or ""): item for item in live_records}
                batch_ids = {str(item["id"]) for item in shard_records}
                overlap = set(live_by_id) & batch_ids
                if overlap:
                    if overlap != batch_ids or manifest.get("status") != "merged":
                        raise ScenarioIntegrationError(f"{kind} draft duplicates a live ID")
                    for item in shard_records:
                        ident = str(item["id"])
                        try:
                            previous = course_content_revisions.predecessor(
                                kind, live_by_id[ident], course_revisions
                            )
                        except ValueError as error:
                            raise ScenarioIntegrationError(str(error)) from error
                        live_projection = without_migration_fields(previous)
                        draft_projection = without_migration_fields(item)
                        if live_projection == draft_projection:
                            continue
                        if not _require_reviewed_copy_revision(
                            kind=kind,
                            ident=ident,
                            draft=draft_projection,
                            live=live_projection,
                            revisions=revisions,
                            batch_revisions=batch_revisions,
                        ):
                            raise ScenarioIntegrationError(
                                f"merged {kind} payload no longer matches its approved draft"
                            )
                        used_revisions.add((kind, ident))
                    already_merged = True
                    continue
                if manifest.get("status") == "merged":
                    raise ScenarioIntegrationError(f"merged manifest is missing live {kind} records")
                target_root[collection] = [*live_records, *shard_records]
                _refresh_meta(target_root, collection)
                target_path.write_text(_json_text(target_root), encoding="utf-8")

        includes_listening = _stage_listening(
            root, data, manifest, records_by_kind.get('scenario', []),
        )
        includes_culture_links = _stage_culture_links(
            root, data, manifest, records_by_kind.get('scenario', []),
        )
        includes_culture_story_arcs = _stage_culture_story_arcs(
            root, data, manifest,
        )

        if already_merged:
            unused_revisions = set(revisions) - used_revisions
            if unused_revisions:
                raise ScenarioIntegrationError(
                    "promoted copy revision ledger contains stale entries: "
                    f"{sorted(unused_revisions)[:5]}"
                )
            curriculum_live = _read_json(data / "curriculum_manifest.json").get("contentLinks")
            known_links = {
                (item.get("contentKind"), item.get("contentId"), item.get("courseUnitId"), item.get("role"))
                for item in curriculum_live or []
                if isinstance(item, dict)
            }
            live_scenarios_by_id = {
                str(item.get("id") or ""): item
                for item in scenario_store.load_scenarios(root / "assets" / "data")
            }
            required_links = set()
            for item in records_by_kind.get("scenario", []):
                ident = str(item["id"])
                live_scenario = live_scenarios_by_id[ident]
                required_links.add(
                    (
                        "scenario",
                        ident,
                        live_scenario.get("courseUnitId"),
                        "assess",
                    )
                )
            if not required_links.issubset(known_links):
                raise ScenarioIntegrationError(
                    "merged scenario batch is missing a current live curriculum link"
                )
            live_backdrops = {
                str(record.get("id") or ""): record.get("backdrop")
                for record in scenario_store.load_scenarios(root / "assets" / "data")
            }
            invalid_backdrops = {
                ident: live_backdrops.get(ident)
                for ident in backdrops
                if live_backdrops.get(ident) not in SCENE_KEYS
            }
            if invalid_backdrops:
                raise ScenarioIntegrationError(
                    "merged scenario batch has missing or invalid live backdrops: "
                    f"{sorted(invalid_backdrops.items())[:5]}"
                )
            issues = ContentValidator(root).validate()
            if issues:
                detail = "\n".join(f"{issue.source}: {issue.message}" for issue in issues)
                raise ScenarioIntegrationError(f"merged scenario batch no longer validates:\n{detail}")
            return ContentValidator(root).inventory_counts(), int(manifest["recordCount"])

        curriculum = _read_json(data / "curriculum_manifest.json")
        links = curriculum.get("contentLinks")
        additions = manifest["contentLinks"]
        if not isinstance(links, list) or any(not isinstance(item, dict) for item in links):
            raise ScenarioIntegrationError("curriculum manifest contentLinks must be an array")
        known = {(item.get("contentKind"), item.get("contentId"), item.get("courseUnitId"), item.get("role")) for item in links}
        for link in additions:
            key = (link.get("contentKind"), link.get("contentId"), link.get("courseUnitId"), link.get("role"))
            if key in known:
                raise ScenarioIntegrationError(f"curriculum link already exists: {key}")
        curriculum["contentLinks"] = [*links, *additions]
        (data / "curriculum_manifest.json").write_text(_json_text(curriculum), encoding="utf-8")

        audit = _read_json(stage_manifest_path)
        counts = ContentValidator(stage).inventory_counts()
        for source in audit.get("sources", []):
            if isinstance(source, dict) and source.get("kind") in counts:
                source["count"] = counts[source["kind"]]
        graph = audit.get("graph")
        course_units = curriculum.get("courseUnits")
        if not isinstance(graph, dict) or not isinstance(course_units, list):
            raise ScenarioIntegrationError(
                "content audit graph and curriculum courseUnits must be present"
            )
        graph["courseUnits"] = len(course_units)
        graph["courseUnitsByLevel"] = {
            level: sum(
                1
                for unit in course_units
                if isinstance(unit, dict)
                and str(unit.get("level", "")).strip().lower() == level
            )
            for level in ("a1", "a2", "b1", "b2", "c1", "c2")
        }
        stage_manifest_path.write_text(_json_text(audit), encoding="utf-8")
        issues = ContentValidator(stage).validate()
        if issues:
            detail = "\n".join(f"{issue.source}: {issue.message}" for issue in issues)
            raise ScenarioIntegrationError(f"staged content validation failed:\n{detail}")

        outputs = {
            root / "assets" / "data" / "curriculum_manifest.json": (data / "curriculum_manifest.json").read_text(encoding="utf-8"),
            # F6 (2026-09-01): 최종 목적지는 tools/content_factory/ 다(번들 제외).
            root / "tools" / "content_factory" / "content_audit_manifest.json": stage_manifest_path.read_text(encoding="utf-8"),
        }
        for kind, records in records_by_kind.items():
            for target_name, _slice in _shard_slices(kind, records):
                outputs[root / "assets" / "data" / target_name] = (
                    data / target_name
                ).read_text(encoding="utf-8")
        if includes_listening:
            outputs[root / 'assets/data/listening_lessons.json'] = (
                data / 'listening_lessons.json'
            ).read_text(encoding='utf-8')
        if includes_culture_links:
            outputs[root / 'assets/data/scenario_culture_links.json'] = (
                data / 'scenario_culture_links.json'
            ).read_text(encoding='utf-8')
        if includes_culture_story_arcs:
            outputs[root / 'assets/data/culture_story_arcs.json'] = (
                data / 'culture_story_arcs.json'
            ).read_text(encoding='utf-8')
        if not apply:
            return counts, int(manifest["recordCount"])
        merged_manifest = dict(manifest)
        merged_manifest["status"] = "merged"
        provenance = dict(merged_manifest.get("provenance") or {})
        provenance["mergedAt"] = date.today().isoformat()
        merged_manifest["provenance"] = provenance
        outputs[manifest_path] = _json_text(merged_manifest)
        originals = {path: path.read_bytes() for path in outputs}
        try:
            for path, content in outputs.items():
                _atomic_write(
                    path,
                    content,
                    allow_in_place_fallback=os.name == "nt",
                )
            final_issues = ContentValidator(root).validate()
            if final_issues:
                detail = "\n".join(f"{issue.source}: {issue.message}" for issue in final_issues)
                raise ScenarioIntegrationError(f"post-write content validation failed:\n{detail}")
        except Exception as error:
            rollback_errors: list[str] = []
            for path, data in originals.items():
                try:
                    _atomic_restore(
                        path,
                        data,
                        allow_in_place_fallback=os.name == "nt",
                    )
                except OSError as rollback_error:
                    rollback_errors.append(f"{path}: {rollback_error}")
            suffix = (
                f"; rollback failed: {'; '.join(rollback_errors)}"
                if rollback_errors
                else ""
            )
            raise ScenarioIntegrationError(
                f"scenario integration rolled back: {error}{suffix}"
            ) from error
    return counts, int(manifest["recordCount"])


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest", default=str(DEFAULT_MANIFEST), help="scenario batch manifest")
    parser.add_argument("--apply", action="store_true", help="write the staged scenario integration")
    args = parser.parse_args()
    try:
        counts, amount = integrate(manifest_path=Path(args.manifest), apply=args.apply)
    except ScenarioIntegrationError as error:
        print(f"ERROR: {error}")
        return 1
    print(f"OK: {'applied' if args.apply else 'preview'} {amount} records; inventory {counts}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
