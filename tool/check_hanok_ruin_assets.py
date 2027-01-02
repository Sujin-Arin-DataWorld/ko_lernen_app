#!/usr/bin/env python3
"""Compare the ruin scenes with their manifest. --write records new renders.

    python3 tool/check_hanok_ruin_assets.py          # check
    python3 tool/check_hanok_ruin_assets.py --write  # after adding renders
"""

import argparse
import hashlib
import json
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[1]
FOLDER = 'assets/illustrations/hanok_ruin'
MANIFEST = 'docs/assets/HANOK_RUIN_SCENES_20261227.json'
SCENE = (1080, 1680)
MAX_BYTES = 480 * 1024

SIZES = {
    **{f'm{i}': SCENE for i in range(4)},
    **{f's{i:02}': SCENE for i in range(17)},
    **{f'p{i:02}': SCENE for i in range(1, 17)},
    **{f'w{i}': SCENE for i in range(1, 4)},
    **{f'changgo_n{i}': SCENE for i in range(4)},
    **{f'changgo_{kind}{i:02}': SCENE for kind in 'ck' for i in range(1, 9)},
    **{f'changgo_e{i}': SCENE for i in (1, 2, 4)},
    **{f'jungmun_n{i}': SCENE for i in range(4)},
    **{f'jungmun_{kind}{i:02}': SCENE for kind in 'ck' for i in range(1, 13)},
    **{f'jungmun_g{i}': SCENE for i in (1, 2)},
    **{f'arae_n{i}': SCENE for i in (0, 3)},
    **{f'arae_{kind}{i:02}': SCENE for kind in 'ck' for i in range(1, 13)},
    'arae_g1': SCENE,
    **{f'privy_n{i}': SCENE for i in (0, 3)},
    **{f'privy_{kind}{i:02}': SCENE for kind in 'ck' for i in range(1, 10)},
    **{f'anchae_n{i}': SCENE for i in (0, 3)},
    **{f'anchae_{kind}{i:02}': SCENE for kind in 'ck' for i in range(1, 15)},
    'anchae_g1': SCENE,
    **{f'store_n{i}': SCENE for i in (0, 3)},
    **{f'store_{kind}{i:02}': SCENE for kind in 'ck' for i in range(1, 12)},
    'g0': SCENE,
    'map': (1080, 1440),
    'map2': (1080, 1440),
    'book': (1000, 1000),
    'gold': (900, 147),
    'lip': (850, 104),
    'panel': (850, 675),
}


def webp_size(data):
    if data[:4] != b'RIFF' or data[8:12] != b'WEBP':
        raise ValueError('not a WebP file')
    kind = data[12:16]
    if kind == b'VP8X':
        return (1 + int.from_bytes(data[24:27], 'little'),
                1 + int.from_bytes(data[27:30], 'little'))
    if kind == b'VP8 ':
        width, height = struct.unpack('<HH', data[26:30])
        return width & 0x3FFF, height & 0x3FFF
    bits = int.from_bytes(data[21:25], 'little')
    return (bits & 0x3FFF) + 1, ((bits >> 14) & 0x3FFF) + 1


def scan(root):
    files = {path.name: path for path in (root / FOLDER).iterdir() if path.is_file()}
    known = {f'{name}.webp' for name in SIZES}
    errors = [f'unexpected file: {name}' for name in sorted(files.keys() - known)]
    assets = []
    for name in sorted(files.keys() & known):
        data = files[name].read_bytes()
        size = webp_size(data)
        if size != SIZES[name[:-5]]:
            errors.append(f'{name}: {size} instead of {SIZES[name[:-5]]}')
        if len(data) > MAX_BYTES:
            errors.append(f'{name}: {len(data)} bytes exceed {MAX_BYTES}')
        assets.append({
            'asset': f'{FOLDER}/{name}',
            'sha256': hashlib.sha256(data).hexdigest(),
            'bytes': len(data),
        })
    return {
        'purpose': 'Hanok tab scenes: ruin, 16 Sarangchae stages, wall, 8 Changgo stages, 12 Jungmunganchae stages, 12 Araechae stages, 9 South privy stages, 14 Anchae stages, 11 Anchae store stages, gate, plot map',
        'canon': 'docs/hanok_canon/ruin/README.md',
        'release': 'Excluded from the public bundle by tool/prepare_public_hanok_bundle.py',
        'assets': assets,
        'pending': sorted(known - files.keys()),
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
        print(f"{len(manifest['assets'])} scenes match, pending: "
              f"{', '.join(manifest['pending']) or 'none'}")
    return 1 if errors else 0


if __name__ == '__main__':
    raise SystemExit(main())
