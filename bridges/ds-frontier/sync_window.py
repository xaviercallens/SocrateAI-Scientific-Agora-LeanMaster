#!/usr/bin/env python3
"""Synchronize the portable Window.lean module into bridges/ds-frontier/FrontierBridge/Window.lean
and verify exact SHA-256 equality (zero source divergence across toolchains)."""

import argparse
import hashlib
import shutil
import sys
from pathlib import Path

BRIDGE_DIR = Path(__file__).resolve().parent
REPO_ROOT = BRIDGE_DIR.parent.parent
SRC = REPO_ROOT / "DualScaleStream2" / "FrontierDS" / "Window.lean"
DST = BRIDGE_DIR / "FrontierBridge" / "Window.lean"


def sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="Only verify SHA-256 equality without copying")
    args = ap.parse_args()

    if not SRC.exists():
        print(f"ERROR: source not found: {SRC}", file=sys.stderr)
        return 2

    if not args.check:
        DST.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(SRC, DST)

    if not DST.exists():
        print(f"ERROR: synced copy missing: {DST}", file=sys.stderr)
        return 1

    h_src = sha256_file(SRC)
    h_dst = sha256_file(DST)
    print(f"SRC {SRC.relative_to(REPO_ROOT)}: {h_src}")
    print(f"DST {DST.relative_to(REPO_ROOT)}: {h_dst}")
    if h_src != h_dst:
        print("MISMATCH: FrontierBridge/Window.lean diverged from portable Window.lean!", file=sys.stderr)
        return 1
    print("SYNC OK: byte-for-byte identical.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
