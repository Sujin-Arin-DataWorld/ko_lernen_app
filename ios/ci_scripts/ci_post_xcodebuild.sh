#!/bin/sh
set -eu

if [ "${CI_XCODEBUILD_ACTION:-}" = archive ] && [ "${CI_XCODEBUILD_EXIT_CODE:-1}" = 0 ]; then
  archive_assets="${CI_ARCHIVE_PATH:?}/Products/Applications/Runner.app/Frameworks/App.framework/flutter_assets"
  test -d "$archive_assets"
  python3 "${CI_PRIMARY_REPOSITORY_PATH:?}/tool/prepare_public_hanok_bundle.py" --verify "$archive_assets"
fi
