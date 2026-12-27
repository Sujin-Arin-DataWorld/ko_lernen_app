#!/usr/bin/env python3
"""Compare the traveler pictures with their manifest. --write records changes.

    python3 tool/check_traveler_assets.py
    python3 tool/check_traveler_assets.py --write
"""

import argparse
import hashlib
import json

from check_hanok_ruin_assets import ROOT, webp_size

FOLDER = 'assets/illustrations/travelers'
MANIFEST = 'docs/assets/TRAVELERS_20261227.json'
MAX_BYTES = 200 * 1024
MAX_SIDE = {'figure': 1120, 'portrait': 408, 'hand': 640}

# traveler: (source figure, sleeve, matches exactly, what differs)
TRAVELERS = {
    'magnolia': ('exec-18bd5963', 'sand-bloom', False, 'same sleeve; hand a little lighter than the face'),
    'willow': ('exec-219aa36d', 'sand-green', True, ''),
    'river': ('exec-3708bf6d', 'slate-cuff', False, 'sleeve is more violet and has a white cuff'),
    'azalea': ('exec-45fbc962', 'coral', False, 'plain sleeve; the jacket has embroidered blossoms'),
    'persimmon': ('exec-61cfce24', 'ochre-bloom', True, ''),
    'plum-blossom': ('exec-706e8c3a', 'lilac', False, 'plain sleeve; the jacket has an embroidered pale cuff'),
    'pine': ('exec-16d4f414', 'pine', False, 'same sleeve; hand a little lighter than the face'),
    'midnight': ('exec-5c508d25', 'indigo', False, 'sleeve is slightly greyer than the coat'),
    'maple': ('exec-7880a952', 'rust', True, ''),
    'harvest': ('exec-21bf9e9f', 'indigo-cuff', False, 'sleeve is greyer, has a white cuff; hand a little lighter'),
    'reed': ('exec-88cc6adc', 'sand', True, ''),
    'moonrise': ('exec-20bbde20', 'plum', True, ''),
}
SPARE_HANDS = ('midnight', 'ochre-bloom-light', 'sand-bloom-cuff', 'slate-fold')


def names():
    hands = {entry[1] for entry in TRAVELERS.values()} | set(SPARE_HANDS)
    return (
        {f'{kind}-{name}' for kind in ('figure', 'portrait') for name in TRAVELERS}
        | {f'hand-{name}' for name in hands}
    )


def scan(root):
    files = {path.name: path for path in (root / FOLDER).iterdir() if path.is_file()}
    known = {f'{name}.webp' for name in names()}
    errors = [f'unexpected: {n}' for n in sorted(files.keys() - known)]
    errors += [f'missing: {n}' for n in sorted(known - files.keys())]
    assets = []
    for name in sorted(files.keys() & known):
        data = files[name].read_bytes()
        width, height = webp_size(data)
        if max(width, height) > MAX_SIDE[name.split('-')[0]] or len(data) > MAX_BYTES:
            errors.append(f'{name}: {width}x{height}, {len(data)} bytes')
        assets.append({
            'asset': f'{FOLDER}/{name}',
            'sha256': hashlib.sha256(data).hexdigest(),
            'bytes': len(data),
        })
    return {
        'purpose': 'Twelve travelers to choose from and their open hands',
        'release': 'Excluded from the public bundle by tool/prepare_public_hanok_bundle.py',
        'travelers': {
            name: {'source': source, 'hand': hand, 'exact': exact, 'difference': note}
            for name, (source, hand, exact, note) in TRAVELERS.items()
        },
        'spareHands': list(SPARE_HANDS),
        'assets': assets,
    }, errors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write', action='store_true')
    args = parser.parse_args()
    manifest, errors = scan(ROOT)
    target = ROOT / MANIFEST
    if args.write and not errors:
        target.write_text(
            json.dumps(manifest, ensure_ascii=False, indent=2) + '\n',
            encoding='utf-8', newline='\n',
        )
    elif not args.write and json.loads(target.read_text(encoding='utf-8')) != manifest:
        errors.append(f'{MANIFEST} is stale; review the files, then use --write')
    for error in errors:
        print(error)
    if not errors:
        print(f"{len(manifest['assets'])} traveler pictures match")
    return 1 if errors else 0


if __name__ == '__main__':
    raise SystemExit(main())
