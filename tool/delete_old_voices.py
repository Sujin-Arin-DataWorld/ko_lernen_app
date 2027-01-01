#!/usr/bin/env python3
"""ElevenLabs 로 만들지 않은 앱 음성(tts/v3)을 Storage 에서 지운다.

elevenlabs_tts.py 가 올린 파일은 uploaded.txt 에 적혀 있다. 거기 없는 파일이
예전 목소리다. 지우기 전에 모두 노트북에 백업하고, 백업된 파일만 지운다.

    python tool/delete_old_voices.py              # 개수만 확인
    python tool/delete_old_voices.py --go         # 앱이 더 안 쓰는 예전 음성만
    python tool/delete_old_voices.py --all --go   # 새 녹음이 없는 문장까지 전부

--all 로 지운 문장은 앱에서 누르는 순간 서버가 Google 목소리로 다시 만든다.
"""
import argparse
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from tool import elevenlabs_tts as E  # noqa: E402
from tool import generate_tts as G  # noqa: E402

BACKUP = os.path.join(G.OUT, "_old_voices_backup")


def old_voices(remote, uploaded, used):
    """(앱이 안 쓰는 예전 음성, 앱이 아직 쓰는 예전 음성)"""
    old = set(remote) - set(uploaded)
    return sorted(old - used), sorted(old & used)


def gcloud(paths, *args):
    urls = "".join(f"gs://{G.BUCKET}/{path}\n" for path in paths)
    subprocess.run(G.gcloud_argv("storage", *args, "--project", G.PROJECT),
                   input=urls.encode("utf-8"), check=True)


def backup(paths, sizes):
    """백업이 온전한 파일만 돌려준다."""
    os.makedirs(BACKUP, exist_ok=True)

    def saved(path):
        local = os.path.join(BACKUP, os.path.basename(path))
        return os.path.exists(local) and os.path.getsize(local) == sizes[path]

    todo = [path for path in paths if not saved(path)]
    if todo:
        gcloud(todo, "cp", "-I", BACKUP)
    return [path for path in paths if saved(path)]


def main(argv=None):
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description="예전 목소리 지우기")
    parser.add_argument("--all", action="store_true", help="새 녹음이 없는 문장까지")
    parser.add_argument("--go", action="store_true", help="백업한 뒤 지운다")
    args = parser.parse_args(argv)

    with open(os.path.join(E.OUT, "uploaded.txt"), encoding="utf-8") as fh:
        uploaded = set(fh.read().split())
    sizes = G.remote_cache_objects()
    if not uploaded or not uploaded & set(sizes):
        raise SystemExit("업로드 기록이 저장소와 맞지 않아 멈춥니다. 지운 것은 없습니다.")
    used = G.canonical_cache_paths() | {G.cache_relative_path(*p) for p in G.collect()}
    unused, needed = old_voices(sizes, uploaded, used)
    print(f"저장소 {len(sizes):,}개: ElevenLabs {len(uploaded & set(sizes)):,}개")
    print(f"예전 목소리, 앱이 안 씀 {len(unused):,}개")
    print(f"예전 목소리, 앱이 아직 씀 (새 녹음 없음) {len(needed):,}개")
    if not args.go:
        return 0
    targets = unused + (needed if args.all else [])
    print(f"지울 파일 {len(targets):,}개. 먼저 {BACKUP} 에 백업합니다.")
    if not targets or input("계속하려면 DELETE 라고 입력: ").strip() != "DELETE":
        print("지운 것은 없습니다.")
        return 0
    safe = backup(targets, sizes)
    if len(safe) != len(targets):
        raise SystemExit(f"백업이 {len(targets) - len(safe):,}개 모자라 멈춥니다. 지운 것은 없습니다.")
    gcloud(safe, "rm", "-I")
    print(f"예전 목소리 {len(safe):,}개를 지웠습니다.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
