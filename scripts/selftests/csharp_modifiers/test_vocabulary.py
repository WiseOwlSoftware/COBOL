#!/usr/bin/env python3
"""The one C# modifier vocabulary of the repository's tools (kb/Work PB6170): its positions agree with C#, its alternation
reads each word whole, THE NET finds a hand-spelled list, and no live tool on the real tree spells its own."""
import re
import sys
from pathlib import Path

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

cs = selftest_cases.subject(__file__)


def case_00_the_positions_agree(expect):
    expect.equal("the abstract flag's words are type modifiers, a local function's are member modifiers, and a "
                 "declaration's are the two positions together",
                 (cs.ABSTRACT <= cs.TYPE, cs.LOCAL_FUNCTION <= cs.MEMBER, cs.DECLARATION == cs.TYPE | cs.MEMBER),
                 (True, True, True))
    expect.equal("C# 15's `closed` is a type modifier that makes a type abstract, and no member modifier (kb/Work PB6168)",
                 ("closed" in cs.TYPE, "closed" in cs.ABSTRACT, "closed" in cs.MEMBER), (True, True, False))


def case_01_a_position_that_repeats_a_word_is_refused(expect):
    path = scratch_dir("csharp-modifiers-") / "words.json"
    path.write_text('{"about": "x", "type": {"about": "y", "words": ["public", "public"]}}', encoding="utf-8", newline="\n")
    try:
        cs.load(path)
        got = "loaded"
    except ValueError as e:
        got = str(e)
    expect.equal("a repeated word is a slip the reader refuses, never a set it quietly makes",
                 got, "words.json: position 'type' repeats a word")


def case_02_an_alternation_reads_each_word_whole(expect):
    rx = re.compile(r"^(?:" + cs.alternation(cs.TYPE) + r"\s+)*(?:class|record|struct)\s+(\w+)", re.M)
    expect.equal("every type modifier is read whole, `closed` and `ref` among them, and no prefix of a longer word",
                 rx.findall("public closed record Node;\ninternal ref struct Walker\ninternal sealed partial class Two\n"
                            "publicx class Three\n"),
                 ["Node", "Walker", "Two"])


def case_03_the_net_finds_a_hand_spelled_list(expect):
    planted = ('A = re.compile(r"(?:public|internal|static|sealed)\\s+")\n'
               "B = ('public', 'private', 'protected', 'internal')\n"
               "$rx = [regex]'(?:public | private|sealed|closed)'\n"
               "C = (public|static|sealed)  # three: no list\n"
               "D = 'public static readonly sealed partial class' # prose: no list\n"
               "E = re.compile(alternation(TYPE))\n")
    expect.equal("a regex alternation, a quoted sequence and a spaced alternation of four or more words are copies; a run "
                 "of three, prose and a built pattern are not", cs.hand_lists(planted), [1, 2, 3])


def case_04_the_audit_on_a_planted_tree(expect):
    repo = ScratchRepo.init(scratch_dir("csharp-modifiers-") / "repo")
    repo.commit("tools", {
        "scripts/csharp_modifiers.py": "W = ('public', 'private', 'protected', 'internal')\n",
        "scripts/reader.py": "import csharp_modifiers\nRX = csharp_modifiers.alternation(csharp_modifiers.TYPE)\n",
        "scripts/forgot.py": "RX = r'(?:public|private|sealed|abstract)\\s+'\n",
        "scripts/gen.ps1": "$rx = [regex]'^(?:(?:public|internal|sealed|closed)\\s+)*class'\n",
        "scripts/selftests/x/test_y.py": "PLANT = 'public|private|sealed|abstract'\n",
        "docs/elsewhere.py": "W = 'public|private|sealed|abstract'\n",
    })
    expect.equal("the audit names each live tool that spells a list (Python and PowerShell) and each reader that no longer "
                 "reads the vocabulary; the module itself, a case file's fixture and a file outside the live trees are not "
                 "tools that read C#",
                 cs.copies(repo.path, ("scripts/reader.py", "scripts/forgot.py")),
                 ["scripts/forgot.py:1: spells the C# modifier words by hand; build the pattern from "
                  "scripts/csharp_modifiers.py (or, in PowerShell, scripts/csharp_modifiers.json) (kb/Work PB6170)",
                  "scripts/gen.ps1:1: spells the C# modifier words by hand; build the pattern from "
                  "scripts/csharp_modifiers.py (or, in PowerShell, scripts/csharp_modifiers.json) (kb/Work PB6170)",
                  "scripts/forgot.py: no longer reads scripts/csharp_modifiers (its module or its JSON)"])


def case_05_the_real_tree(expect):
    repo = Path(cs.__file__).resolve().parents[1]
    expect.equal("THE REAL TREE: no live tool but the vocabulary spells the C# modifier words by hand, and every reader "
                 "the note named reads it (kb/Work PB6170)", cs.copies(repo), [])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
