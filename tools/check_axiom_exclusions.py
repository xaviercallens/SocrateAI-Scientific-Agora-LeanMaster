#!/usr/bin/env python3
"""
tools/check_axiom_exclusions.py — enforce the owner's rule "pas d'axiom" with its explicit exclusion list (D-1, 2026-12-05).

Every `axiom` declaration in the repository's .lean files must appear in docs/axiom_exclusions.json under the given
repository key (same path and name). Fails closed:
  exit 1  an axiom that is not excluded (a violation), or an exclusion whose axiom no longer exists (stale list);
  exit 2  the list or the repository key cannot be read.
Usage:
  python3 tools/check_axiom_exclusions.py --repo S1 --root /path/to/checkout [--ref origin/main]
With --ref, files are read from that git ref (git grep), so an uncommitted working tree does not matter.
Controls: tools/test_check_axiom_exclusions.py.
"""
import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

LIST = Path(__file__).resolve().parent.parent / "docs" / "axiom_exclusions.json"
DECL = re.compile(r"^\s*(?:@\[[^\]]*\]\s*)?(?:private\s+|protected\s+|noncomputable\s+)*axiom\s+([^\s:({\[]+)")


def strip_comments(text):
    out, i, depth, n = [], 0, 0, len(text)
    while i < n:
        two = text[i:i + 2]
        if two == "/-":
            depth += 1; i += 2
        elif two == "-/" and depth:
            depth -= 1; i += 2
        elif depth:
            out.append("\n" if text[i] == "\n" else " "); i += 1
        elif two == "--":
            j = text.find("\n", i); i = n if j < 0 else j
        else:
            out.append(text[i]); i += 1
    return "".join(out)


def lean_files(root, ref):
    if ref:
        names = subprocess.run(["git", "-C", str(root), "ls-tree", "-r", "--name-only", ref],
                               capture_output=True, text=True, check=True).stdout.split()
        for nm in names:
            if nm.endswith(".lean"):
                yield nm, subprocess.run(["git", "-C", str(root), "show", f"{ref}:{nm}"],
                                         capture_output=True, text=True).stdout
    else:
        for p in Path(root).rglob("*.lean"):
            if ".lake" in p.parts:
                continue
            yield str(p.relative_to(root)), p.read_text(errors="replace")


def found_axioms(root, ref):
    out = []
    for path, text in lean_files(root, ref):
        for k, line in enumerate(strip_comments(text).splitlines(), 1):
            m = DECL.match(line)
            if m:
                out.append((path, m.group(1).split(".")[-1], k))
    return out


def check(found, excluded):
    allowed = {(e["path"], e["name"].split(".")[-1]) for e in excluded}
    seen = {(p, n) for p, n, _ in found}
    violations = [(p, n, k) for p, n, k in found if (p, n) not in allowed]
    stale = sorted(allowed - seen)
    return violations, stale


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", required=True)
    ap.add_argument("--root", required=True, type=Path)
    ap.add_argument("--ref", default=None)
    ap.add_argument("--list", default=LIST, type=Path)
    a = ap.parse_args(argv)
    try:
        excluded = json.loads(a.list.read_text())["repositories"][a.repo]["excluded"]
    except (OSError, KeyError, json.JSONDecodeError) as e:
        print("ERROR reading exclusion list:", e); return 2
    found = found_axioms(a.root, a.ref)
    violations, stale = check(found, excluded)
    for p, n, k in violations:
        print(f"VIOLATION  {p}:{k}  axiom {n}  (not in the exclusion list)")
    for p, n in stale:
        print(f"STALE      {p}  axiom {n}  (excluded but no longer declared)")
    print(f"{a.repo}: {len(found)} axiom declarations, {len(found) - len(violations)} excluded, "
          f"{len(violations)} violations, {len(stale)} stale exclusions")
    return 1 if violations or stale else 0


if __name__ == "__main__":
    sys.exit(main())
