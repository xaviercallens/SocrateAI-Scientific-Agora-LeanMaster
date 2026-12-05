#!/usr/bin/env python3
"""Controls for tools/check_axiom_exclusions.py (a checker that cannot fail is not a checker)."""
import sys, tempfile, json
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_axiom_exclusions as c

fails = []
def ok(name, cond):
    print(("ok    " if cond else "FAIL  ") + name)
    if not cond: fails.append(name)

d = Path(tempfile.mkdtemp())
(d / "A.lean").write_text("/- axiom in_block : False -/\n-- axiom in_line : False\ntheorem t : True := trivial\naxiom planted : False\n")
(d / "B.lean").write_text("@[simp] private axiom sneaky : 1 = 2\n")
lst = d / "l.json"
def run(excl):
    lst.write_text(json.dumps({"repositories": {"R": {"excluded": excl}}}))
    return c.main(["--repo", "R", "--root", str(d), "--list", str(lst)])

found = c.found_axioms(d, None)
ok("P0 finds exactly the two real declarations (comments ignored, modifiers seen)",
   sorted((p, n) for p, n, _ in found) == [("A.lean", "planted"), ("B.lean", "sneaky")])
ok("P1 both excluded -> exit 0", run([{"path": "A.lean", "name": "planted"}, {"path": "B.lean", "name": "sneaky"}]) == 0)
ok("N1 one not excluded -> exit 1", run([{"path": "A.lean", "name": "planted"}]) == 1)
ok("N2 stale exclusion -> exit 1", run([{"path": "A.lean", "name": "planted"}, {"path": "B.lean", "name": "sneaky"},
                                        {"path": "C.lean", "name": "gone"}]) == 1)
ok("N3 same name, wrong path -> exit 1", run([{"path": "A.lean", "name": "planted"}, {"path": "X.lean", "name": "sneaky"}]) == 1)
ok("N4 unknown repo key -> exit 2", c.main(["--repo", "nope", "--root", str(d), "--list", str(lst)]) == 2)
print("all controls passed" if not fails else f"FAILED: {fails}")
sys.exit(1 if fails else 0)
