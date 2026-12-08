"""csharp_modifiers.py — THE C# MODIFIER VOCABULARY OF THE REPOSITORY'S TOOLS, BY POSITION (kb/Work PB6170).

    import csharp_modifiers as cs                         # scripts/ is on every tool's module path
    cs.TYPE, cs.MEMBER, cs.DECLARATION, cs.LOCAL_FUNCTION, cs.ACCESS, cs.ABSTRACT   # frozensets of words
    cs.alternation(cs.TYPE)                               # a regex alternation group of the words: `(?:public|...)`
    python scripts/self_tests.py --only scripts/selftests/csharp_modifiers/test_vocabulary.py   # its cases and THE NET

⛔ WHY ONE VOCABULARY. Six repository tools read C# by pattern (the code-location resolver's twin, the drift-rule index,
the source-unit reader, the branch survey, the build graph's audit, the vault-reference generator), and each wrote the
words that may open a declaration by hand, ten copies in all. When C# 15's `closed` reached 20 records (kb/Work PB6168),
the resolver's copy did not know it and lost every `closed` type (SpecTraceabilityInventoryDriftTests red), and the
branch review found three more copies that had to learn it by hand. The words live ONCE, in csharp_modifiers.json beside
this file (read here for Python and by scripts/gen-vault-reference.ps1 for PowerShell), named by the POSITION they may
stand in, because every tool reads one position: a type header, a member header, a local function, or the abstract flag.
A reader that needs less than a position SUBTRACTS from it and says why (a `new` expression also opens a statement).

THE POSITIONS (csharp_modifiers.json carries each one's `about`):
  TYPE            a type declaration's modifiers (class, struct, interface, enum, record, delegate)
  MEMBER          a non-type member declaration's modifiers (and `scoped`)
  DECLARATION     TYPE | MEMBER: what may open any declaration in a type's body, a nested type's included
  LOCAL_FUNCTION  a local function's modifiers
  ACCESS          the accessibility modifiers (`public`, `private`, `protected`, `internal`; not the contextual `file`)
  ABSTRACT        the type modifiers that make a type abstract (`abstract`, and `closed`, implicitly abstract)

THE NET (`hand_lists`; `copies` runs it over every live tool, and the self-test holds the real tree to it): a run of FOUR
or more of these words joined as a regex alternation (`public|internal|...`) or as quoted items of a sequence
(`"public", "private", ...`) is a hand-spelled copy. A whitespace-separated word string (a triple-quoted string split on
whitespace) is outside the net, because the code-location resolver's KEYWORDS (every reserved C# keyword, a different
vocabulary) is written that way.
"""
from __future__ import annotations

import json
import re
from pathlib import Path

THIS = "scripts/csharp_modifiers.py"
DATA = Path(__file__).resolve().with_suffix(".json")
#: The readers that spell no list of their own (each builds its pattern from this module or its JSON).
READERS = ("scripts/spec/code_location.py", "scripts/spec/drift_rules.py", "scripts/arch/source_units.py",
           "scripts/prune_worktrees.py", "scripts/buildgraph.py", "scripts/gen-vault-reference.ps1")


def load(path: Path = DATA) -> dict[str, frozenset[str]]:
    """{position: its words} from the JSON at `path`; a position that repeats a word is refused (a slip, never a set)."""
    data = json.loads(path.read_text(encoding="utf-8"))
    out = {}
    for position, entry in data.items():
        if position == "about":
            continue
        words = entry["words"]
        if len(set(words)) != len(words):
            raise ValueError(f"{path.name}: position {position!r} repeats a word")
        out[position] = frozenset(words)
    return out


_POSITIONS = load()
TYPE: frozenset[str] = _POSITIONS["type"]
MEMBER: frozenset[str] = _POSITIONS["member"]
DECLARATION: frozenset[str] = TYPE | MEMBER
LOCAL_FUNCTION: frozenset[str] = _POSITIONS["local_function"]
ACCESS: frozenset[str] = _POSITIONS["access"]
ABSTRACT: frozenset[str] = _POSITIONS["abstract"]


def alternation(words: frozenset[str]) -> str:
    """A non-capturing regex group matching any one of `words` (longest first, so no word is cut to a shorter one; a
    caller anchors its end with the separator it reads, `\\s+` or `[ \\t]+`)."""
    return "(?:" + "|".join(sorted(words, key=lambda w: (-len(w), w))) + ")"


_W = alternation(DECLARATION)
#: A hand-spelled list: four or more modifier words joined by `|` or by quote-comma-quote (THE NET in the docstring).
_HAND_LIST = re.compile(rf"(?<![\w-])\b{_W}\b(?:(?:\s*\|\s*|[\"']\s*,\s*[\"']){_W}\b){{3,}}")


def hand_lists(text: str) -> list[int]:
    """The 1-based line numbers where `text` spells a list of modifier words by hand (THE NET)."""
    return [text.count("\n", 0, m.start()) + 1 for m in _HAND_LIST.finditer(text)]


def copies(repo: Path, readers: tuple[str, ...] = READERS) -> list[str]:
    """THE AUDIT over `repo`: every live tool (.py, .ps1, .psm1) but this module that spells a modifier list by hand, and
    every one of `readers` that no longer reads the vocabulary at all."""
    import live_tools  # noqa: PLC0415  (only the audit lists the trees)
    bad = []
    for rel in live_tools.tracked(repo, (".py", ".ps1", ".psm1")):
        if rel == THIS or "/selftests/" in f"/{rel}":
            continue
        for line in hand_lists((repo / rel).read_text(encoding="utf-8", errors="replace")):
            bad.append(f"{rel}:{line}: spells the C# modifier words by hand; build the pattern from "
                       "scripts/csharp_modifiers.py (or, in PowerShell, scripts/csharp_modifiers.json) (kb/Work PB6170)")
    bad += [f"{rel}: no longer reads scripts/csharp_modifiers (its module or its JSON)" for rel in readers
            if "csharp_modifiers" not in (repo / rel).read_text(encoding="utf-8")]
    return bad
