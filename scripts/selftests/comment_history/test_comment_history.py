#!/usr/bin/env python3
"""Cases of scripts/comment_history.py (kb/Work PB6973): what a comment may not say, the comment-only proof of each file
kind (an edit to code or to a string is caught, an edit to a comment is not), and the mechanical strip (a pointer list
goes, its sentence keeps its punctuation and the marker keeps its space).
Run: python scripts/self_tests.py --only scripts/selftests/comment_history/test_comment_history.py"""
from __future__ import annotations

import pathlib
import re
import sys
import tempfile

import scratch_repo
import selftest_cases
from standard_streams import ensure_utf8

ch = selftest_cases.subject(__file__)   # scripts/comment_history.py


def _same(name: str, old: str, new: str) -> bool:
    p = pathlib.Path(name)
    return ch.code_only(p, old) == ch.code_only(p, new)


def case_010_the_marks(expect):
    tmp = pathlib.Path(scratch_repo.scratch_dir("comment-history-")) / "x.py"
    tmp.write_text('def f():\n    """Done 2026-11-30, wave 20262384; it used to fail (R1-3)."""\n    return 1  # fine\n',
                   encoding="utf-8", newline="\n")
    kinds = sorted({what for _, what, _ in ch.violations(tmp)})
    expect.equal("a date, a wave number, a review round id and the past tense of the code are marks",
                 kinds, ["date", "past tense of the code", "review round id", "wave/run number"])


def case_020_python_proof(expect):
    old = 'def f():\n    """Doc."""\n    x = "a#b"  # note\n    return x\n'
    expect.equal("a comment and a docstring may change", _same("a.py", old, old.replace("# note", "# other")
                                                                .replace('"""Doc."""', '"""Other."""')), True)
    expect.equal("a string may not", _same("a.py", old, old.replace('"a#b"', '"a#c"')), False)


def case_030_csharp_proof(expect):
    old = 'class C {\n  // note\n  string s = "// not a comment";\n}\n'
    expect.equal("a // comment may change", _same("a.cs", old, old.replace("// note", "// other")), True)
    expect.equal("a string that looks like a comment may not", _same("a.cs", old, old.replace("not a comment", "x")), False)


def case_040_powershell_proof_reads_here_strings_as_code(expect):
    old = "# note\n$h = @'\n# data, not a comment\n'@\nWrite-Output $h\n"
    expect.equal("a comment may change", _same("a.ps1", old, old.replace("# note", "# other")), True)
    expect.equal("a here-string line that starts with # is code", _same("a.ps1", old, old.replace("# data", "# other")),
                 False)


def case_050_shell_proof_reads_heredocs_as_code(expect):
    old = "#!/bin/sh\n# note\ncat <<EOF\n# data\nEOF\necho ok\n"
    expect.equal("a whole-line comment may change", _same("a.sh", old, old.replace("# note", "# other")), True)
    expect.equal("a heredoc line that starts with # is code", _same("a.sh", old, old.replace("# data", "# other")), False)


def case_060_no_proof_no_edit(expect):
    try:
        ch.code_only(pathlib.Path("a.js"), "// x\n")
        refused = False
    except ValueError:
        refused = True
    expect.equal("a file kind with no independent reading is refused, never read by the scanner's own heuristic",
                 refused, True)


def case_070_strip(expect):
    root = pathlib.Path(scratch_repo.scratch_dir("comment-history-"))
    p = root / "s.py"
    p.write_text("x = 1  # the value (kb/Work PB11, R1-2).\n# (PB22) leads a line\n"
                 "# a sentence ends here\n# (PB33). next\n", encoding="utf-8", newline="\n")
    old_repo = ch.REPO
    ch.REPO = root
    try:
        ch.strip([str(p)])
    finally:
        ch.REPO = old_repo
    expect.equal("the list goes with its space; a marker keeps its space; stranded punctuation joins the line above",
                 p.read_text(encoding="utf-8"),
                 "x = 1  # the value.\n# leads a line\n# a sentence ends here.\n# next\n")


def case_080_a_missing_path_is_refused(expect):
    # a path list written with CRLF names "file.cs\r": scanning it as zero marks would be a false GREEN
    refused = False
    try:
        ch.files(["src/no-such-file.cs\r"])
    except SystemExit as e:
        refused = "no such path" in str(e)
    expect.equal("a path that names nothing stops the scan", refused, True)


def case_090_a_quote_of_the_standard_is_not_history(expect):
    quoted = '    // §2023:13.18.33.1: "level numbers 66, 77, and 88 are used to identify special entries"'
    own = "    // this method used to read the entry-bind default"
    expect.equal("a verbatim run of the standard keeps its past tense",
                 ch.quotes_the_standard(quoted, re.search(r"used to", quoted), True), True)
    expect.equal("the code's own past tense is still history",
                 ch.quotes_the_standard(own, re.search(r"used to", own), True), False)
    italic = '    // GR7 k6: "<i>only literal-1 is used to represent the character in the native character set</i>"'
    expect.equal("a quotation set in documentation markup is still the standard's text",
                 ch.quotes_the_standard(italic, re.search(r"used to", italic), True), True)
    expect.equal("a run the standard contains, written outside quotation marks, is the comment's own sentence",
                 ch.quotes_the_standard(quoted, re.search(r"used to", quoted), False), False)


def case_100_quotation_and_every_match(expect):
    with tempfile.TemporaryDirectory() as d:
        path = pathlib.Path(d) / "Q.cs"
        path.write_text(
            "// the procedure is used to determine the value it returns\n"
            '// GR1: "The subscript that is used to determine the occurrence"; the binder no longer reads it\n'
            '// §2023:13.18.33.1: "Level numbers 1 through 49 indicate the position of a data item or screen item\n'
            '// within the hierarchical structure ... In addition, level numbers 66, 77, and 88 are used to identify\n'
            '// special entries."\n'
            "int x;\n"
            "// level numbers 66, 77, and 88 are used to identify special entries\n"
            "// every temporary area no longer than data-name-1 reads the same\n",
            encoding="utf-8", newline="\n")
        found = [(n, text) for n, _, text in ch.violations(path)]
    expect.equal("an unquoted spec run, the second match after a quoted one, and a quote that ended before code; "
                 "'no longer than' is a comparison, not history",
                 found, [(1, "used to"), (2, "no longer"), (7, "used to")])


def case_170_doc_pointers(expect):
    kinds = {"PB10": "decision", "PB11": "defect", "PB12": "analysis"}
    real = ch.note_kind
    ch.note_kind = lambda note: kinds.get(note, "missing")
    try:
        got = [ch.doc_pointers(line) for line in (
            "One reader (kb/Work PB11, PB12) of the rule.",
            "One reader of the rule (kb/Work PB10, PB11).",
            "The rule (the fence; kb/Work PB11).",
            "The rule ([[PB11]]) holds.",
            "The rule (PB11: the fence) holds.",
            "Set by the owner (owner 2026-11-10) and (2026-11-11).",
            "Wrapped (kb/Work PB11,",
            'cells: ["A.1", "(kb/Work PB11) **Partial**"]',
        )]
    finally:
        ch.note_kind = real
    expect.equal("a pointer to a defect or analysis note goes, a rule note stays, a line ending inside a pointer is left",
                 got, ["One reader of the rule.", "One reader of the rule (kb/Work PB10).", "The rule (the fence).",
                       "The rule holds.", "The rule (the fence) holds.",
                       "Set by the owner (owner decision) and.", "Wrapped (kb/Work PB11,",
                       'cells: ["A.1", "**Partial**"]'])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
