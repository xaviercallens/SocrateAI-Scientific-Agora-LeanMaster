"""Unit tests for strip_comments of tools/statement_lock.py (Lean comments are removed before hashing)."""

import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO / "tools"))

from statement_lock import strip_comments  # noqa: E402


def test_line_comment_is_removed_and_the_line_break_is_kept():
    assert strip_comments("def a := 1 -- one\ndef b := 2\n") == "def a := 1 \ndef b := 2\n"


def test_block_comment_is_removed():
    assert strip_comments("x /- note -/ y") == "x  y"


def test_block_comments_nest():
    assert strip_comments("a /- outer /- inner -/ still outer -/ b") == "a  b"


def test_a_theorem_line_inside_a_docstring_disappears():
    source = "/-- Proof idea:\ntheorem fake : False\n-/\ntheorem real : True := trivial\n"
    out = strip_comments(source)
    assert "fake" not in out
    assert out.strip() == "theorem real : True := trivial"


def test_code_between_two_comments_is_kept():
    assert strip_comments("/- a -/def f := 0/- b -/") == "def f := 0"


def test_text_without_comment_is_unchanged():
    source = "theorem t (n : Nat) : n - n = 0 := by omega\n"
    assert strip_comments(source) == source
