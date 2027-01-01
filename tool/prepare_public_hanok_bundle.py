#!/usr/bin/env python3
'''Stage the public Hanok art subset in a disposable store build checkout.'''

import argparse
from pathlib import Path
import re
from zipfile import ZipFile

from android_artwork_manifest import MANIFEST, ROOT, public_families, render_manifest, resolve_sources

PRIVATE_PREFIXES = (
    'assets/illustrations/ildu_r16/',
    'assets/illustrations/ildu_r16_layers/',
    'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/hanok_ruin/',
    'assets/illustrations/travelers/',
    'assets/video/hanok/',
)
PRIVATE_HANOK_IMAGES = {
    'assets/illustrations/hanok/estate_overview.webp',
    'assets/illustrations/hanok/ildu_v3_preview.png',
    'assets/illustrations/hanok/sarangbang_empty.png',
}


def is_private(path):
    name = str(path).replace('\\', '/')
    return any(prefix in name for prefix in PRIVATE_PREFIXES) or any(
        name.endswith('/' + asset) or name == asset for asset in PRIVATE_HANOK_IMAGES
    )


def verify_public_assets(paths):
    for path in paths:
        if is_private(path):
            raise ValueError(f'Unfinished Hanok art is in the public bundle: {path}')


def prepare(root, android):
    pubspec = root / 'pubspec.yaml'
    source = pubspec.read_text(encoding='utf-8')
    kept = []
    for line in source.splitlines(keepends=True):
        item = re.match(r'^    - ([^#\s]+)', line)
        if item and item[1] == 'assets/illustrations/hanok/':
            kept.extend(
                f'    - {asset.relative_to(root).as_posix()}\n'
                for asset in sorted((root / item[1]).iterdir())
                if asset.is_file() and not is_private(asset)
            )
        elif not item or not is_private(item[1]):
            kept.append(line)
    if ''.join(kept) == source:
        raise ValueError('No private Hanok asset entries found in the build source')
    if android:
        expected, authorities = resolve_sources(root, public_families())
        (root / MANIFEST).write_text(
            render_manifest(expected, authorities), encoding='utf-8', newline='\n',
        )
    with pubspec.open('w', encoding='utf-8', newline='\n') as output:
        output.writelines(kept)
    print('Excluded unfinished R16 artwork from the public Hanok payload.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--android', action='store_true')
    parser.add_argument('--verify', type=Path)
    args = parser.parse_args()
    if args.verify:
        if args.verify.is_dir():
            verify_public_assets(args.verify.rglob('*'))
        else:
            with ZipFile(args.verify) as archive:
                verify_public_assets(archive.namelist())
    else:
        prepare(ROOT, args.android)


if __name__ == '__main__':
    main()
