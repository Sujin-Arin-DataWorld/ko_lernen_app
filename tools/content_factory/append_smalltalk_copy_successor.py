#!/usr/bin/env python3
"""Append one exact post-promotion copy successor to the Small Talk chain.

Small Talk copy is frozen through an editorial successor chain (see
``smalltalk_editorial_revisions.py``). A later copy pass may not edit
``assets/data/smalltalk.json`` directly: every changed text leaf must be
recorded in a new successor ledger whose predecessor is the current chain tip,
so source builders, enrichment and every ledger that pins an older overlay
keep resolving to the live row.

This tool writes that successor from an explicit edit spec. It never changes
ids, levels, categories, kinds, relationship contexts, list lengths or any
non-text field, and the loader re-validates the result on every import.

Usage:
    python3 tools/content_factory/append_smalltalk_copy_successor.py \
        --spec tools/content_factory/drafts/smalltalk_copy_review_20261223.json \
        --ledger tools/content_factory/review/smalltalk_editorial_successors_20261223.json \
        --write

The new ledger only takes effect once its path is registered at the end of
``load_revisions`` in ``smalltalk_editorial_revisions.py`` with the current
chain tip as its predecessor.
"""
from __future__ import annotations

import argparse
import copy
import hashlib
import json
from pathlib import Path
import subprocess
import sys
from typing import Any

sys.path.insert(0, str(Path(__file__).resolve().parent))
import smalltalk_editorial_revisions as editorial  # noqa: E402
from copy_field_path import text_field  # noqa: E402

ROOT = editorial.ROOT
SCOPE = 'assets/data/smalltalk.json'
ROUTE_KEYS = ('id', 'level', 'category', 'kind', 'relationshipContext')


def _git(*args: str) -> str:
    return subprocess.run(['git', *args], cwd=ROOT, check=True,
                          capture_output=True, text=True).stdout


def build_successor(spec: dict[str, Any], live: dict[str, Any], chain: dict[str, Any],
                    *, predecessor_ref: str, source_commit: str) -> tuple[dict[str, Any], dict[str, Any]]:
    phrases = {row['id']: row for row in live['phrases']}
    updated = copy.deepcopy(live)
    updated_by_id = {row['id']: row for row in updated['phrases']}
    entries = []
    seen = set()
    for item in spec['entries']:
        ident = item['id']
        if ident in seen or ident not in phrases:
            raise ValueError(f'{ident}: unknown or duplicate smalltalk id in spec')
        seen.add(ident)
        reason = item.get('reason', '')
        if not isinstance(reason, str) or not reason.strip():
            raise ValueError(f'{ident}: every successor needs its copy rationale')
        before = copy.deepcopy(phrases[ident])
        after = updated_by_id[ident]
        for field, value in item['changes'].items():
            if field.split('.')[0] in ROUTE_KEYS or field.endswith('turnKind'):
                raise ValueError(f'{ident}.{field}: copy successors may not change routing fields')
            parent, key = text_field(after, field)
            if not isinstance(value, str) or not value.strip():
                raise ValueError(f'{ident}.{field}: needs nonempty text')
            if parent[key] == value:
                raise ValueError(f'{ident}.{field}: unchanged value in spec')
            parent[key] = value
        fields = editorial._changed_text_fields(before, after)
        previous = chain.get(ident)
        before_sha = editorial.fingerprint(before)
        if previous is not None:
            if previous['afterSha256'] != before_sha:
                raise ValueError(f'{ident}: live row does not match the current chain tip')
            kind, predecessor_after = 'editorial_chain', previous['afterSha256']
        else:
            kind, predecessor_after = 'source_git', before_sha
        entries.append({
            'id': ident,
            'fields': fields,
            'before': before,
            'after': copy.deepcopy(after),
            'beforeSha256': before_sha,
            'afterSha256': editorial.fingerprint(after),
            'predecessorKind': kind,
            'predecessorAfterSha256': predecessor_after,
            'reason': reason.strip(),
        })
    receipt = hashlib.sha256(json.dumps(spec, ensure_ascii=False, sort_keys=True,
                                        separators=(',', ':')).encode()).hexdigest()
    ledger = {
        'schemaVersion': 1,
        'scope': SCOPE,
        'reviewStatus': 'MODEL_REVIEW_ONLY',
        'humanApprovalClaim': False,
        'humanReviewStatus': 'required_before_native-quality-claim',
        'predecessorLedger': predecessor_ref,
        'predecessorLedgerSha256': hashlib.sha256((ROOT / predecessor_ref).read_bytes()).hexdigest(),
        'sourceGitCommit': source_commit,
        'sourceGitPath': SCOPE,
        'authoringReceiptSha256': receipt,
        'entries': entries,
    }
    return ledger, updated


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--spec', required=True)
    parser.add_argument('--ledger', required=True)
    parser.add_argument('--predecessor', default=editorial.HELD_FOLLOWUP_SUCCESSOR_REF)
    parser.add_argument('--write', action='store_true')
    args = parser.parse_args()

    ledger_path = ROOT / args.ledger
    if ledger_path.exists():
        raise SystemExit(f'{args.ledger} already exists; successors are append-only')
    source_commit = _git('rev-parse', 'HEAD').strip()
    head_bytes = _git('show', f'HEAD:{SCOPE}').encode()
    live_path = ROOT / SCOPE
    if live_path.read_bytes() != head_bytes:
        raise SystemExit(f'{SCOPE} differs from HEAD; author successors from a clean source')
    live = json.loads(head_bytes)
    chain = editorial.load_revisions(ROOT)
    spec = json.loads((ROOT / args.spec).read_text(encoding='utf-8'))
    ledger, updated = build_successor(spec, live, chain, predecessor_ref=args.predecessor,
                                      source_commit=source_commit)
    print(f'{len(ledger["entries"])} rows, '
          f'{sum(len(e["fields"]) for e in ledger["entries"])} text fields')
    if args.write:
        ledger_path.write_text(json.dumps(ledger, ensure_ascii=False, indent=2), encoding='utf-8')
        live_path.write_text(json.dumps(updated, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
