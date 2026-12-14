#!/usr/bin/env python3
"""Drift test for the architectural-invariant rules.

Four independent checks, because a rule set can fail in several opposite directions:

  0. EVERY rule must be TEXT: a single `pattern-regex`, which semgrep matches over the file's characters. semgrep's C#
     grammar does not read every construct of C# 12-14 (an `allows ref struct` anti-constraint; a positional `var (…)`
     pattern, which costs the whole file) and, on a construct it cannot read, SKIPS the span: an
     AST rule (`pattern`, `patterns`, `pattern-either`, `pattern-inside`, ...) is blind there, and `patterns:` even
     over regexes loses a file wholesale (the product's large files, the data binder among them, are in that state), so this script
     reads the scan's `errors[]` as well as its `results`. A rule that needs the parser is REFUSED here, naming its keys.
  1. EVERY rule must still FIRE where a test says it must. `testdata/Violations.cs` (a file semgrep reads) holds one
     violation per rule and LINE CONTROLS: a trailing `FIRES <rule>` marker says that rule hits that line, `QUIET` that no
     rule does (a `//` inside a string or char literal must not hide a violation, a `//` comment must). `testdata/unparsed/`
     holds one file per rule, named for it, whose violation sits on a line semgrep's grammar cannot read (a C# 13 `allows
     ref struct` anti-constraint): the rule must fire ON a line semgrep itself reports as an unread (`PartialParsing`) span, and a file
     semgrep now reads in full fails as an obsolete control. A rule that silently stops matching
     reports zero findings and looks green -- strictly worse than no rule. This has already happened once: an invented
     `pattern-not-inside` suppression construct disabled two rules while the scan still said "success". The path-scoped
     rules are re-run with their `paths:` filter stripped, since the testdata lives outside src/.
  2. The scan's `errors[]` is READ, in the testdata and in the greenfield tree. A `PartialParsing` span is counted and
     reported (`--gaps` lists them): the text rules of check 0 still match across it -- measured on the product tree, where
     the regexes and an independent Python pass agree file by file. ANYTHING ELSE fails and names the file: a whole-file
     "Syntax error" removes the file from every rule (a text rule's hit there is dropped too), and a timeout or a rule
     error is a rule that did not run. No count is a measurement while one stands. Every scan runs with no per-file time
     limit (`--timeout 0`), and only a parse failure makes a file "unreadable": a timeout under host load would read as
     one, so the check would name a different set of files each run.
  3. Every finding in the greenfield tree is one the baseline (`baseline.json`) lists, BY IDENTITY
     (DESIGN-landing-pipeline.md section 5.4, `Finding`): the rule, the file, the text the rule matched with each run of
     white space read as one space, and the finding's ordinal among the rule's findings in that file with that text.
     A finding no entry names fails the check. An entry no finding matches is reported, and `--update-baseline` drops
     it; it refuses to add an entry unless `--grow` gives each one its `--reason`. The baseline holds entries only: no
     count, which two branches that each fix a finding of one rule would merge into a ceiling one too high.

Usage:  python scripts/semgrep/verify.py [--gaps] [--update-baseline [--grow --reason TEXT]]
        python scripts/semgrep/verify.py --self-test
"""
from __future__ import annotations

import argparse
import functools
import json
import pathlib
import re
import subprocess
import sys
import tempfile
from collections import Counter
from typing import Callable, Iterable, NamedTuple
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
CONFIG = HERE / "invariants.yml"
TESTDATA = HERE / "testdata"
BASELINE = HERE / "baseline.json"
#: The baseline's own statement of what it is, the `note` every write of it carries.
BASELINE_NOTE = ("The findings of scripts/semgrep/invariants.yml in the product tree that stand, each by its identity "
                 "(DESIGN-landing-pipeline.md section 5.4): the rule, the file, the text the rule matched with each run of "
                 "white space as one space, and its ordinal among the rule's findings in that file with that text, in file "
                 "order. No line number, so an edit above a finding moves none. scripts/semgrep/verify.py fails on a "
                 "finding no entry names, and --update-baseline drops an entry no finding matches. An entry a change adds "
                 "carries its reason (the PIN GROWTH audit, scripts/pin_growth.py).")
#: The fields of an entry that make its identity, in the order the baseline writes them; `reason` follows them.
IDENTITY_FIELDS = ("rule", "path", "match", "ordinal")
#: One recorded semgrep scan of the product tree, the input the self-test computes CHECK 3's identities from (no
#: semgrep runs in a self-test): the scan's own results and, for each, the text between its offsets.
RECORDED_SCAN = TESTDATA / "greenfield-scan.json"
#: Check 1's second control: one file per rule, `<rule id>.cs`, each with a violation on a line semgrep's
#: C# grammar cannot read.
UNPARSED_DIR = TESTDATA / "unparsed"
#: The text rules that skip a `//` comment all begin with this prefix: a character that is no part of a
#: literal, a `/` that does not start a comment, or a WHOLE string / verbatim string / char literal, so a `//` inside a
#: literal is consumed with it and only a comment's `//` stops the match. invariants.yml cannot share it (YAML has no
#: interpolation), so `prefix_drift` holds each copy to this text. `\x27` is the apostrophe, which a single-quoted YAML
#: scalar cannot carry bare.
CODE_PREFIX = (r'(?:[^\n"\x27/@]|/(?!/)|@(?!")|"(?:[^"\\\n]|\\.)*"|@"(?:[^"\n]|"")*"|'
               r'\x27(?:[^\x27\\\n]|\\.)*\x27)*?')
#: A line control in Violations.cs (check 1): the rule that must hit the line, or QUIET (no rule may).
LINE_FIRES = re.compile(r"\bFIRES\s+(\S+)\s*$")

GREENFIELD = [
    "src/WiseOwl.Cobol.Cli", "src/WiseOwl.Cobol.Compiler", "src/WiseOwl.Cobol.Editions",
    "src/WiseOwl.Cobol.Frontend", "src/WiseOwl.Cobol.Runtime",
]

#: The product files semgrep's grammar cannot read AT ALL (a whole-file "Syntax error"), each with the
#: first member a prefix bisect at member boundaries found it failing on (a whole-file failure is semgrep giving up after
#: enough unreadable C# 12-14 constructs, so the member is where it tips, not a single cause). A rule hit in such a file is
#: DROPPED, text rule or not, so check 2 fails the moment one would appear; until then the file is a place no rule has
#: looked, and it is named here or the check fails. An entry whose file semgrep now reads is stale and fails too. Each
#: file is valid C# the product writes on purpose, and is not reshaped to dodge a tool's parser (CLAUDE.md rule 4).
WHOLE_FILE_UNREADABLE = {
    "src/WiseOwl.Cobol.Compiler/Binding/FileControlBinder.cs":
        "line 544: `is var (…)`, a positional var pattern (`Expected explicit type`)",
    "src/WiseOwl.Cobol.Compiler/Binding/IntrinsicArgumentRules.cs":
        "line 1490: `is not var (…)`, a positional var pattern (`Expected explicit type`)",
    "src/WiseOwl.Cobol.Compiler/Binding/NameTables/NameSet.cs":
        "line 80: `is var (…)`, a positional var pattern (`Expected explicit type`)",
    "src/WiseOwl.Cobol.Compiler/Binding/NameTables/ProcedureNames.cs":
        "line 89: `is not var (…)`, a positional var pattern (`Expected explicit type`)",
    "src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/KeyedIoBinder.cs":
        "line 129: `is var (…)`, a positional var pattern (`Expected explicit type`)",
    "src/WiseOwl.Cobol.Compiler/Binding/UserWordDeclarations.cs":
        "line 177: `is not var (…)`, a positional var pattern (`Expected explicit type`)",
    "src/WiseOwl.Cobol.Compiler/Oo/RepositorySpecifierAnswers.cs":
        "line 92: `is var (…)`, a positional var pattern (`Expected explicit type`)",
    "src/WiseOwl.Cobol.Compiler/Validation/VersionConformancePass.cs":
        "first failing member: UsageConstructId (line 790), a conditional chain of `is { } x && …` arms",
    "src/WiseOwl.Cobol.Frontend/Common/SourceTextDecoder.cs":
        "line 72: `is var (…)`, a positional var pattern (`Expected explicit type`)",
    "src/WiseOwl.Cobol.Frontend/Parsing/OffendingPosition.cs":
        "line 97: `is not var (…)`, a positional var pattern (`Expected explicit type`)",
    "src/WiseOwl.Cobol.Frontend/Preprocessor/ConditionalCompilationProcessor.cs":
        "line 526: `is var (…)`, a positional var pattern (`Expected explicit type`)",
    "src/WiseOwl.Cobol.Frontend/Preprocessor/ReplacingOperandReader.cs":
        "line 186: `is not var (…)`, a positional var pattern (`Expected explicit type`)",
}

#: The keys a TEXT rule may carry (check 0). `pattern-regex` is the one matcher; a `patterns:` block, a `pattern:`, a
#: `pattern-either`, a `pattern-not-regex` or a `metavariable-regex` is a combination semgrep evaluates over a parse tree.
TEXT_RULE_KEYS = frozenset({"id", "languages", "severity", "message", "paths", "pattern-regex", "metadata"})

#: No per-file time limit on any scan. semgrep's default (`--timeout 5`, seconds per rule per file, at
#: 14 jobs) is exceeded under gate load by the largest files, and a timed-out file was then read as a file semgrep cannot
#: read at all: check 2 FAILed on a different set of "unreadable" files each run (RuntimeApi.cs, DataBinder.cs, …) and
#: PASSed on a rerun. A scan is measured whole or not at all; SCAN_LIMIT_S bounds a hung scan. Every scan goes through
#: `scan`, which carries both, so no caller can drop either (r2_inputs included).
NO_FILE_TIMEOUT = ["--timeout", "0"]

#: The whole scan's limit in seconds. A scan that exceeds it stops its caller, naming the limit: it measured nothing.
SCAN_LIMIT_S = 900

#: The `errors[]` types that mean semgrep's grammar rejected the whole file. Anything else that is not a partial parse
#: (a timeout, an out-of-memory, a fatal error) means the scan did not finish, never that the file is unreadable.
PARSE_FAILURE_TYPES = frozenset({"Syntax error", "Lexical error", "Other syntax error"})


def scan(args: list[str], cwd: pathlib.Path = REPO) -> subprocess.CompletedProcess:
    """`semgrep scan --metrics=off --json -q --timeout 0 <args>` run from `cwd`, the ONE way any script runs semgrep: no
    per-file time limit, and the whole scan bounded by SCAN_LIMIT_S. A scan past the limit, or one that printed nothing,
    exits naming why; it never returns as a result."""
    cmd = ["semgrep", "scan", "--metrics=off", "--json", "-q", *NO_FILE_TIMEOUT, *args]
    try:
        proc = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace", cwd=str(cwd),
                              timeout=SCAN_LIMIT_S)
    except subprocess.TimeoutExpired:
        sys.exit(f"semgrep did not finish within {SCAN_LIMIT_S} s, so it measured nothing (kb/Work PB5977): {' '.join(cmd)}")
    if not proc.stdout.strip():
        sys.exit(f"semgrep produced no output.\n{proc.stderr[-2000:]}")
    return proc


#: A semgrep scan started by a script: Python's argument list (`"semgrep", "scan"`) or a shell's command (`semgrep scan`,
#: `semgrep --config`, `semgrep ci`); `semgrep --version` (toolchain.py) scans nothing.
_SCAN_CALL = {".py": re.compile(r"""["']semgrep["']\s*,\s*["'](?:scan|ci|--config)"""),
              ".ps1": re.compile(r"\bsemgrep(?:\.exe)?\s+(?:scan|ci|--config)\b", re.I),
              ".sh": re.compile(r"\bsemgrep\s+(?:scan|ci|--config)\b")}


def semgrep_runners() -> list[str]:
    """`<path>:<function>` (or `<path>:<line>` outside a Python function) for every place under scripts/ that starts a
    semgrep scan, sorted: the drift guard over `scan` being the only one."""
    found = set()
    for path in sorted((REPO / "scripts").rglob("*")):
        pattern = _SCAN_CALL.get(path.suffix)
        if pattern is None or not path.is_file():
            continue
        lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
        rel = path.relative_to(REPO).as_posix()
        for n, line in enumerate(lines):
            if pattern.search(line):
                owner = next((m.group(1) for ln in reversed(lines[:n + 1])
                              if (m := re.match(r"def (\w+)\(", ln))), None) if path.suffix == ".py" else None
                found.add(f"{rel}:{owner or n + 1}")
    return sorted(found)


def run(config: pathlib.Path, targets: list[str], no_git_ignore: bool = False) -> dict:
    """One `semgrep scan --json`, whole: `results` AND `errors` (never `results` alone)."""
    return json.loads(scan(["--config", str(config), *(["--no-git-ignore"] if no_git_ignore else []), *targets]).stdout)


def rule_ids(config: pathlib.Path) -> list[str]:
    return re.findall(r"^\s*-\s+id:\s*(\S+)", config.read_text(encoding="utf-8"), re.M)


def rule_keys(config_text: str) -> dict[str, list[str]]:
    """Each rule's own keys, in order, by rule id. A rule starts at `  - id:` and its keys sit at four spaces; a
    message's continuation lines and a `paths:` list sit deeper, a comment is skipped."""
    keys: dict[str, list[str]] = {}
    current: list[str] | None = None
    for line in config_text.splitlines():
        m = re.match(r"^  - id:\s*(\S+)", line)
        if m:
            current = keys.setdefault(m.group(1), ["id"])
            continue
        m = re.match(r"^    ([a-z][a-z-]*):", line)
        if m and current is not None:
            current.append(m.group(1))
    return keys


def parser_dependence(config_text: str) -> list[str]:
    """Check 0: one line per rule that needs semgrep's parser -- or has no single `pattern-regex` to run without one."""
    refused = []
    for rid, keys in rule_keys(config_text).items():
        extra = sorted(set(keys) - TEXT_RULE_KEYS)
        if extra:
            refused.append(f"{rid}: carries {', '.join(extra)}, which a text rule does not use (the pattern keys are evaluated over a parse tree)")
        elif keys.count("pattern-regex") != 1:
            refused.append(f"{rid}: carries {keys.count('pattern-regex')} `pattern-regex` keys, not exactly one")
    return refused


def rule_regexes(config_text: str) -> dict[str, str]:
    """Each rule's `pattern-regex` by rule id, as the regex (a single-quoted YAML scalar, its `''` read as `'`)."""
    out: dict[str, str] = {}
    for m in re.finditer(r"^  - id:\s*(\S+)(.*?)(?=^  - id:|\Z)", config_text, re.M | re.S):
        pm = re.search(r"^    pattern-regex: '(.*)'[ \t]*$", m.group(2), re.M)
        if pm:
            out[m.group(1)] = pm.group(1).replace("''", "'")
    return out


#: The rules that do NOT skip a comment or a string literal, each with why. Every other rule bans CODE, so a
#: comment that names the banned thing is no violation: it opens with `(?m)^` + CODE_PREFIX, and check 0 refuses one that does
#: not (the no-biginteger rule counted two comment lines of Pow10.cs as violations because it had no prefix).
TEXT_SPAN_RULES = {
    "wiseowl-cobol-no-silent-todo": "it matches the marker inside a `//` comment, which is where a TODO lives",
    "wiseowl-cobol-integer-value-cast-narrowed": "it matches the generated C# a lowering writes INSIDE a string literal",
}


def prefix_drift(config_text: str) -> list[str]:
    """Check 0: every rule's regex opens with `(?m)^` + CODE_PREFIX exactly, except the TEXT_SPAN_RULES, and none may use
    the tempered form `(?:(?!//)[^\\n])*?`, which rules a match out after a `//` inside a string literal.
    The rules that skip a comment share one text, which the YAML cannot interpolate."""
    problems = []
    regexes = rule_regexes(config_text)
    for rid, rx in regexes.items():
        if "(?!//)" in rx:
            problems.append(f"{rid}: uses the tempered `(?!//)` prefix, which hides a violation after a `//` inside a "
                            "string; begin with verify.CODE_PREFIX")
        elif rid in TEXT_SPAN_RULES:
            if rx.startswith("(?m)^" + CODE_PREFIX):
                problems.append(f"{rid}: is a TEXT_SPAN_RULES rule ({TEXT_SPAN_RULES[rid]}) yet skips comments and strings")
        elif not rx.startswith("(?m)^" + CODE_PREFIX):
            problems.append(f"{rid}: bans code, so it must open with `(?m)^` + verify.CODE_PREFIX (a comment naming the "
                            "banned thing is no violation), or be listed in TEXT_SPAN_RULES with why")
    return problems


def unparsed_control_problems(declared: list[str], present: set[str], hits: dict[str, dict[str, set[int]]],
                              spans: dict[str, list[tuple[int, int]]]) -> list[str]:
    """Check 1, the unparsed controls: one file `<rule id>.cs` per declared rule (`present`: the names found), the rule
    firing in it ON a line inside a span semgrep reports unread (`hits`: file name -> rule -> lines; `spans`: file name ->
    (first, last) lines). A file with no unread span is an obsolete control, which fails, never a NOTE that passes."""
    problems = []
    for rid in declared:
        name = f"{rid}.cs"
        if name not in present:
            problems.append(f"{rid}: no control file unparsed/{name}")
            continue
        lines = hits.get(name, {}).get(rid, set())
        unread = spans.get(name, [])
        if not unread:
            problems.append(f"unparsed/{name}: semgrep reads it in full now, so it no longer proves the rule matches where the "
                            "grammar fails; use a construct semgrep cannot read")
        elif not lines:
            problems.append(f"{rid}: does not fire in unparsed/{name}")
        elif not any(a <= line <= b for line in lines for a, b in unread):
            problems.append(f"{rid}: fires in unparsed/{name} only outside the spans semgrep cannot read "
                            f"(lines {sorted(lines)}, unread {unread})")
    problems += [f"unparsed/{name}: names no declared rule" for name in sorted(present - {f"{r}.cs" for r in declared})]
    return problems


def line_problems(source: str, hits: dict[str, set[int]]) -> list[str]:
    """Check 1, the line controls of Violations.cs: a line ending `FIRES <rule>` must be hit by that rule, and one ending
    `QUIET` by none (`hits`: rule id -> the lines it hit in the file)."""
    problems = []
    for n, line in enumerate(source.splitlines(), 1):
        fires = LINE_FIRES.search(line)
        if fires and n not in hits.get(fires.group(1), set()):
            problems.append(f"Violations.cs:{n}: {fires.group(1)} must fire here and does not")
        elif line.rstrip().endswith("QUIET"):
            problems += [f"Violations.cs:{n}: {rid} fires on a line that must stay quiet"
                         for rid in sorted(hits) if n in hits[rid]]
    return problems


def is_partial_parse(e: dict) -> bool:
    kind = e.get("type")
    return isinstance(kind, list) and bool(kind) and kind[0] == "PartialParsing"


def is_parse_failure(e: dict) -> bool:
    """A whole-file parse failure: semgrep's grammar rejected the file (never a timeout or another unfinished scan)."""
    kind = e.get("type")
    return isinstance(kind, str) and kind in PARSE_FAILURE_TYPES and bool(error_path(e))


def error_path(e: dict) -> str:
    """The file an `errors[]` entry names, forward-slashed ('' when it names none, as a timeout does)."""
    return str(e.get("path") or "").replace("\\", "/")


def describe_error(e: dict) -> str:
    """One line for a non-partial entry: `file  type: first line of the message`."""
    what = (e.get("message") or "").splitlines()[0] if e.get("message") else ""
    return f"{error_path(e) or '(no file)'}  {e.get('type')}: {what}"


def classify_errors(errors: list[dict]) -> tuple[list[str], list[str]]:
    """Check 2: (the `PartialParsing` spans as `file:first-last`, the FATAL entries as one line each). Fatal is everything
    but a partial parse: a whole-file "Syntax error" (the file is removed from every rule), a timeout, a rule error --
    `file  type: first line of the message`. Every reader of a semgrep scan's `errors[]` reads it through here or through
    `is_partial_parse` / `error_path` / `describe_error` (`scripts/arch/r2_inputs.py`'s `run_semgrep` does)."""
    spans = [f"{path}:{first}-{last}" for path, first, last in partial_spans(errors)]
    fatal = [describe_error(e) for e in errors if not is_partial_parse(e)]
    return sorted(set(spans)), fatal


def partial_spans(errors: list[dict]) -> list[tuple[str, int, int]]:
    """Every unread span of the `PartialParsing` entries, as (forward-slashed path, first line, last line)."""
    return [(str(span["path"]).replace("\\", "/"), span["start"]["line"], span["end"]["line"])
            for e in errors if is_partial_parse(e)
            for span in e["type"][1]]   # ["PartialParsing", [{"path", "start": {"line"}, "end": {"line"}}, ...]]


def unreadable_files(cwd: pathlib.Path = REPO, targets: list[str] = GREENFIELD) -> tuple[set[str], list[str]]:
    """(the files under `targets` that semgrep's grammar cannot read at all, the spans it reads only in part), paths as
    semgrep prints them for these targets run from `cwd`. A throwaway AST pattern forces the parse of every file, which no
    text rule does until it has a hit. A forced parse that did not finish (a timeout, any error that is neither a parse
    failure nor a partial parse) stops the caller with the entries named: it measured nothing."""
    errors = json.loads(scan(["--pattern", "class $C { ... }", "--lang", "csharp", *targets], cwd).stdout)["errors"]
    return whole_file_failures(errors), classify_errors(errors)[0]


def whole_file_failures(errors: list[dict]) -> set[str]:
    """The files a forced parse's `errors[]` shows semgrep's grammar rejects wholly; exits naming every entry that is
    neither that nor a partial parse, since such a scan did not finish and its file is not known to be unreadable."""
    unfinished = [describe_error(e) for e in errors if not is_partial_parse(e) and not is_parse_failure(e)]
    if unfinished:
        sys.exit("semgrep's forced parse did not finish, so no file is known unreadable (kb/Work PB5977):\n  "
                 + "\n  ".join(unfinished))
    return {error_path(e) for e in errors if is_parse_failure(e)}


def exception_drift(found: set[str], named: dict[str, str]) -> tuple[list[str], list[str]]:
    """(files semgrep cannot read that no exception names, exceptions naming a file semgrep reads now)."""
    return sorted(found - set(named)), sorted(set(named) - found)


class Finding(NamedTuple):
    """THE IDENTITY OF A FINDING (check 3; DESIGN-landing-pipeline.md section 5.4): the rule, the file (as semgrep
    prints it for the scan's targets, forward-slashed), the text the rule matched (`normalised`), and the finding's
    ordinal among the rule's findings in that file with that text, in file order, from 1. No line number, so an edit
    above a finding moves none of the four; the ordinal tells two findings of one text apart. Within such a group the
    ordinal is a count: two branches that each remove one of it merge into a list one entry too long, which the
    settler (scripts/settle.py) drops after the merge."""
    rule: str
    path: str
    match: str
    ordinal: int


def normalised(text: str) -> str:
    """A matched text as an identity holds it: each run of white space one space, none at either end (a re-indented or
    re-wrapped match is the same finding)."""
    return " ".join(text.split())


def identified(results: Iterable[dict], read: Callable[[str], bytes]) -> dict[Finding, dict]:
    """Each of a scan's `results` by its identity, computed from semgrep's own output: the rule its `check_id` ends
    with, its `path` forward-slashed, and the text between its BYTE offsets (`start.offset`, `end.offset`) of the file
    `read` returns for that path, decoded as UTF-8. semgrep prints `extra.lines` as "requires login" to a scan that is
    not logged in, so the file is the one source of the text. The ordinal numbers the results of one rule, path and
    text by their start offset."""
    starts: dict[tuple[str, str, str], list[tuple[int, dict]]] = {}
    for r in results:
        path = str(r["path"]).replace("\\", "/")
        start, end = r["start"]["offset"], r["end"]["offset"]
        text = normalised(read(path)[start:end].decode("utf-8", errors="replace"))
        starts.setdefault((str(r["check_id"]).split(".")[-1], path, text), []).append((start, r))
    return {Finding(*key, n): r for key, group in starts.items()
            for n, (_, r) in enumerate(sorted(group, key=lambda pair: pair[0]), 1)}


def tree_reader(root: pathlib.Path = REPO) -> Callable[[str], bytes]:
    """The bytes of a scanned file by the path semgrep printed, relative to the scan's directory `root`, each file
    read once."""
    return functools.cache(lambda path: (root / path).read_bytes())


def baseline_rows(doc: object) -> list[dict]:
    """The entries of a parsed baseline (None: the file is absent, so none). Any other shape than an object whose
    `findings` is a list of entries is a ValueError."""
    if doc is None:
        return []
    rows = doc.get("findings") if isinstance(doc, dict) else None
    if not isinstance(rows, list) or not all(isinstance(r, dict) for r in rows):
        raise ValueError("not a baseline of findings: an object whose `findings` is a list of entries")
    return rows


def entry_identity(row: dict) -> Finding:
    """An entry's identity: its rule, path, match and ordinal. Its reason is no part of it, so a reworded reason is the
    same entry."""
    rule, path, match, ordinal = (row.get(k) for k in IDENTITY_FIELDS)
    if not (all(isinstance(v, str) and v for v in (rule, path, match))
            and isinstance(ordinal, int) and not isinstance(ordinal, bool) and ordinal >= 1):
        raise ValueError(f"not a finding entry (a rule, a path, a match and an ordinal from 1): {row!r}")
    return Finding(rule, path, match, ordinal)


def baseline_identities(doc: object) -> list[Finding]:
    """THE BASELINE'S ENTRIES BY IDENTITY, the one reading of them: check 3 and `--update-baseline` here, the PIN GROWTH
    audit's `findings` kind (scripts/pin_growth.py) and the settler's proof that a settle only shrank the file
    (scripts/settle.py) all read the file through this."""
    return [entry_identity(row) for row in baseline_rows(doc)]


def compare(listed: Iterable[Finding], found: Iterable[Finding]) -> tuple[list[Finding], list[Finding]]:
    """Check 3: (the findings no entry names, the entries no finding matches), each sorted. Both are multisets, so an
    entry listed twice for one finding is one entry too many."""
    held, seen = Counter(list(listed)), Counter(list(found))   # list(): a mapping would be read as counts
    return sorted((seen - held).elements()), sorted((held - seen).elements())


def updated(doc: object, found: Iterable[Finding], grow_reason: str | None = None) -> dict:
    """The baseline `--update-baseline` writes from `doc` (the parsed file, None when absent) and the tree's findings:
    each entry a finding still matches, its reason kept, and none of the rest; with `grow_reason`, each finding no entry
    names is added with it. Sorted by identity, each entry's fields in IDENTITY_FIELDS order and its reason last."""
    found = list(found)
    present = set(found)
    kept: dict[Finding, object] = {}
    for row in baseline_rows(doc):
        identity = entry_identity(row)
        if identity in present and identity not in kept:
            kept[identity] = row.get("reason")
    if grow_reason is not None:
        for f in found:
            kept.setdefault(f, grow_reason)
    return {"note": BASELINE_NOTE,
            "findings": [{**f._asdict(), "reason": kept[f]} for f in sorted(kept)]}


def baseline_text(doc: dict) -> str:
    """The baseline's text: two-space JSON, each entry an object of its own, so removing a finding removes its own lines:
    two branches that each remove a finding apart from the other's merge clean, and two that remove adjacent entries
    conflict."""
    return json.dumps(doc, indent=2, ensure_ascii=False) + "\n"


def describe(f: Finding, result: dict | None = None) -> str:
    """One line for a finding: the rule, the file (with the line semgrep reported, when the scan holds it), the ordinal
    and the matched text."""
    where = f"{f.path}:{result['start']['line']}" if result is not None else f.path
    return f"{f.rule}  {where}  #{f.ordinal}  {f.match}"


def strip_paths(config: pathlib.Path, into: pathlib.Path) -> pathlib.Path:
    """Copy the config with every `paths:` block removed, so path-scoped rules can be fire-tested. The copy goes into
    the caller's own directory `into`, never a fixed name in the machine-wide temp directory."""
    out, skipping, skip_indent = [], False, 0
    for line in config.read_text(encoding="utf-8").splitlines():
        stripped = line.strip()
        indent = len(line) - len(line.lstrip())
        if skipping:
            if stripped and indent <= skip_indent:
                skipping = False
            else:
                continue
        if stripped.startswith("paths:"):
            skipping, skip_indent = True, indent
            continue
        out.append(line)
    copy = into / "invariants-nopaths.yml"
    copy.write_text("\n".join(out) + "\n", encoding="utf-8", newline="\n")
    return copy


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--update-baseline", action="store_true",
                    help="drop each entry that matches no finding of the tree; refuses when the tree holds one the baseline "
                         "does not list")
    ap.add_argument("--grow", action="store_true",
                    help="with --update-baseline: also list each finding the baseline does not, with --reason (a rule that "
                         "lands or widens over findings that stand)")
    ap.add_argument("--reason", help="with --grow: why each finding it lists stands")
    ap.add_argument("--gaps", action="store_true", help="list every span semgrep's C# grammar could not read")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    if args.grow and not (args.update_baseline and args.reason and args.reason.strip()):
        ap.error("--grow lists findings in the baseline, so it needs --update-baseline and a --reason that says why they stand")
    if args.reason is not None and not args.grow:
        ap.error("--reason is the reason of the findings --grow lists")
    if args.self_test:
        return self_test()

    declared = rule_ids(CONFIG)
    print(f"{len(declared)} rules declared.\n")

    # ---- Check 0: no rule needs semgrep's C# parser ----------------------------------------------------------
    config_text = CONFIG.read_text(encoding="utf-8")
    refused = parser_dependence(config_text) + prefix_drift(config_text)
    print("CHECK 0 — every rule is text (one `pattern-regex`), so semgrep's C# grammar cannot blind it")
    for line in refused:
        print(f"   REFUSED  {line}")
    if refused:
        print(f"\nFAIL: {len(refused)} rule problem(s): a rule that needs semgrep's parser is blind over every span or file it")
        print("      cannot read (C# 12-14 constructs the product uses: a positional `var (…)` pattern, `allows ref struct`),")
        print("      and a line prefix that is not CODE_PREFIX hides a violation after a `//` inside a string. Write each rule")
        print("      as one `pattern-regex`, or enforce it with a Roslyn check.")
        return 1
    print("   OK    all rules are text, and the comment-skipping prefix is the one CODE_PREFIX\n")

    # ---- Check 1: every rule fires where a test says it must ----------------------------------------------------
    with tempfile.TemporaryDirectory(prefix="wiseowl-cobol-semgrep-") as tmp:
        scan = run(strip_paths(CONFIG, pathlib.Path(tmp)), [str(TESTDATA)], no_git_ignore=True)
    hit_lines: dict[str, dict[str, set[int]]] = {}   # file name -> rule -> lines
    for r in scan["results"]:
        hit_lines.setdefault(pathlib.PurePath(r["path"]).name, {}).setdefault(
            r["check_id"].split(".")[-1], set()).add(r["start"]["line"])
    unread: dict[str, list[tuple[int, int]]] = {}    # file name -> the spans semgrep reports unread
    for path, first, last in partial_spans(scan["errors"]):
        unread.setdefault(pathlib.PurePath(path).name, []).append((first, last))
    print("CHECK 1 — every rule fires in Violations.cs, on its line controls, and inside an unread span of its own control")
    dead = 0
    for r in declared:
        ok = r in hit_lines.get("Violations.cs", {})
        dead += not ok
        print(f"   {'OK  ' if ok else 'DEAD'}  Violations.cs: {r}")
    problems = line_problems((TESTDATA / "Violations.cs").read_text(encoding="utf-8"), hit_lines.get("Violations.cs", {}))
    problems += unparsed_control_problems(
        declared, {p.name for p in UNPARSED_DIR.glob("*.cs")}, hit_lines, unread)
    for line in problems:
        print(f"   DEAD  {line}")
    if dead or problems:
        print(f"\nFAIL: {dead + len(problems)} control(s) failed. A rule that never fires is worse than no rule —")
        print("      it reports green. Fix the pattern or remove the rule.")
        return 1
    print(f"   OK    the line controls hold, and all {len(declared)} rules fire inside a span semgrep cannot read")
    fatal = classify_errors(scan["errors"])[1]

    # ---- Check 2: the scan's errors[] are read, not dropped -------------------------------------------------------
    result = run(CONFIG, GREENFIELD)
    fatal += classify_errors(result["errors"])[1]
    print("\nCHECK 2 — the scans' errors[]")
    whole, spans = unreadable_files()
    files = {s.rsplit(":", 1)[0] for s in spans}
    print(f"   {len(spans)} span(s) in {len(files)} product file(s) that semgrep's C# grammar reads only in part; every rule is text, "
          "so they are matched across (--gaps lists them)")
    if args.gaps:
        for s in sorted(spans):
            print(f"      {s}")
    for line in fatal:
        print(f"   UNMEASURED  {line}")
    if fatal:
        print(f"\nFAIL: {len(fatal)} error(s) are not a partial parse: a file removed from every rule, a timeout or a rule error —")
        print("      no finding below is a measurement while one stands.")
        return 1
    print("   OK    no whole-file, timeout or rule error")
    unnamed, stale = exception_drift(whole, WHOLE_FILE_UNREADABLE)
    for path in unnamed:
        print(f"   UNNAMED  {path}: semgrep cannot read it at all, so a hit there is dropped (name it in WHOLE_FILE_UNREADABLE with a reason)")
    for path in stale:
        print(f"   STALE    {path}: semgrep reads it now (delete its WHOLE_FILE_UNREADABLE entry)")
    if unnamed or stale:
        print(f"\nFAIL: {len(unnamed)} unreadable file(s) unnamed, {len(stale)} stale exception(s).")
        return 1
    print(f"   OK    the {len(WHOLE_FILE_UNREADABLE)} file(s) semgrep cannot read at all are named, with a reason\n")

    # ---- Check 3: every finding is one the baseline lists, by identity ---------------------------------------------
    scanned = identified(result["results"], tree_reader())
    doc = json.loads(BASELINE.read_text(encoding="utf-8")) if BASELINE.exists() else None
    shown = BASELINE.relative_to(REPO).as_posix()
    try:
        new, gone = compare(baseline_identities(doc), scanned)
    except ValueError as e:
        print(f"FAIL: {shown} is not a baseline of findings, so no finding is judged: {e}")
        return 1
    print(f"CHECK 3 — each of the tree's {len(scanned)} finding(s) is one {shown} lists, by identity "
          f"({len(baseline_rows(doc))} entr(ies))")
    for f in new:
        print(f"   NEW   {describe(f, scanned[f])}")
    for f in gone:
        print(f"   GONE  {describe(f)}")
    if args.update_baseline:
        if new and not args.grow:
            print(f"\nREFUSED: {len(new)} finding(s) the baseline does not list, and it only shrinks: fix each, or list it "
                  "with --grow --reason <why it stands>. Nothing written.")
            return 1
        out = updated(doc, scanned, args.reason if args.grow else None)
        text = baseline_text(out)
        if not BASELINE.is_file() or BASELINE.read_text(encoding="utf-8") != text:
            BASELINE.write_text(text, encoding="utf-8", newline="\n")
        print(f"\nBaseline {shown}: {len(out['findings'])} finding(s) listed, {len(gone)} dropped, "
              f"{len(new) if args.grow else 0} added")
        return 0
    if new:
        print(f"\nFAIL: {len(new)} finding(s) the baseline does not list. Fix each, or list it with --update-baseline "
              "--grow --reason <why it stands>.")
        return 1
    if gone:
        print(f"\n{len(gone)} entr(ies) the baseline lists that match no finding of the tree: --update-baseline drops them.")
    print("\nPASS")
    return 0


def self_test() -> int:
    """The pure parts, against fixtures (no semgrep is needed, so CI's audits run it): the real config is text, a rule
    that needs the parser is refused, every kind of unmeasured place is named, and check 3 judges each finding by its
    identity, computed from a recorded scan (RECORDED_SCAN), with the replay of two branches that each fix a finding of
    one rule merged by git in a scratch repository."""
    failures: list[str] = []

    def expect(label: str, got, want) -> None:
        ok = got == want
        print(f"  {'ok  ' if ok else 'FAIL'} {label}" + ("" if ok else f": got {got!r}, want {want!r}"))
        if not ok:
            failures.append(label)

    syntax = {"type": "Syntax error", "path": "src/A.cs", "message": "Syntax error at line src/A.cs:1:"}
    timeout = {"type": "Timeout", "path": "src/B.cs", "message": "Timeout when running - on src/B.cs"}
    partial = {"type": ["PartialParsing", [{"path": "src/C.cs", "start": {"line": 1}, "end": {"line": 2}}]]}
    expect("a whole-file syntax error is a parse failure, a timeout and a partial parse are not",
           [is_parse_failure(e) for e in (syntax, timeout, partial)], [True, False, False])
    expect("the forced parse's unreadable files are its parse failures only",
           whole_file_failures([syntax, partial]), {"src/A.cs"})
    try:
        whole_file_failures([syntax, timeout])
        stopped = ""
    except SystemExit as stop:
        stopped = str(stop.code)
    expect("a timed-out forced parse stops, naming the file, and never counts it unreadable",
           "src/B.cs  Timeout" in stopped, True)
    expect("every scan runs with no per-file time limit", NO_FILE_TIMEOUT, ["--timeout", "0"])
    # `scan` itself: the command carries `--timeout 0` and the call the scan limit,
    # and a scan past the limit exits rather than returning
    seen: list = []
    real_run = subprocess.run

    def fake_run(cmd, **kw):
        seen.append((cmd, kw))
        return subprocess.CompletedProcess(cmd, 0, stdout='{"results": [], "errors": []}', stderr="")
    subprocess.run = fake_run
    try:
        run(pathlib.Path("cfg.yml"), ["src"])
        unreadable_files(REPO, ["src"])
    finally:
        subprocess.run = real_run
    expect("both callers scan through `scan`, with no per-file limit and the whole-scan limit",
           [(c[c.index("--timeout"):c.index("--timeout") + 2], kw.get("timeout")) for c, kw in seen],
           [(["--timeout", "0"], SCAN_LIMIT_S)] * 2)

    def hung_run(cmd, **kw):
        raise subprocess.TimeoutExpired(cmd, kw.get("timeout"))
    subprocess.run = hung_run
    try:
        scan(["src"])
        outcome = "returned"
    except SystemExit as e:
        outcome = "exit: " + ("names the limit" if str(SCAN_LIMIT_S) in str(e.code) else str(e.code))
    finally:
        subprocess.run = real_run
    expect("a scan past the whole-scan limit exits, naming the limit", outcome, "exit: names the limit")
    # the drift guard: `scan` stays the ONE place any script runs semgrep,
    # so no caller can run it without `--timeout 0` or the whole-scan limit
    expect("no script but `scan` runs a semgrep scan", semgrep_runners(), ["scripts/semgrep/verify.py:scan"])

    expect("the real invariants.yml is all text (check 0 refuses nothing)",
           parser_dependence(CONFIG.read_text(encoding="utf-8")), [])
    expect("the real invariants.yml declares every rule once", len(rule_ids(CONFIG)), len(rule_keys(CONFIG.read_text(encoding="utf-8"))))

    text_rule = "  - id: ok-rule\n    languages: [csharp]\n    severity: ERROR\n    message: >-\n      pattern: a message line\n" \
                "    paths:\n      include:\n        - \"src/**\"\n    pattern-regex: 'x'\n"
    expect("a single pattern-regex with a paths block and a message mentioning `pattern:` is text",
           parser_dependence(text_rule), [])
    for label, body in {
        "`pattern:`": "    pattern: Emit($A, ...)\n",
        "`patterns:` of two regexes": "    patterns:\n      - pattern-regex: 'a'\n      - pattern-not-regex: 'b'\n",
        "`pattern-either:`": "    pattern-either:\n      - pattern: a\n",
        "`pattern-inside` beside the regex": "    pattern-regex: 'a'\n    pattern-inside: class $C { ... }\n",
        "`metavariable-regex`": "    pattern-regex: 'a'\n    metavariable-regex: {}\n",
    }.items():
        refused = parser_dependence("  - id: bad-rule\n    languages: [csharp]\n" + body)
        expect(f"a rule with {label} is refused, by its id", [r.split(":")[0] for r in refused], ["bad-rule"])
    expect("a rule with no pattern-regex is refused",
           len(parser_dependence("  - id: empty-rule\n    languages: [csharp]\n    severity: ERROR\n")), 1)
    expect("a rule with two pattern-regex keys is refused",
           len(parser_dependence("  - id: twice\n    pattern-regex: 'a'\n    pattern-regex: 'b'\n")), 1)

    config_text = CONFIG.read_text(encoding="utf-8")
    expect("the real invariants.yml's comment-skipping rules all open with CODE_PREFIX", prefix_drift(config_text), [])
    expect("a rule with the tempered `(?!//)` prefix, or a prefix of its own, is refused by id",
           [r.split(":")[0] for r in prefix_drift(
               "  - id: old\n    pattern-regex: '(?m)^(?:(?!//)[^\\n])*?decimal'\n"
               "  - id: own\n    pattern-regex: '(?m)^(?:[^/])*?decimal'\n"
               "  - id: ok\n    pattern-regex: '(?m)^" + CODE_PREFIX + "decimal'\n")], ["old", "own"])
    # A rule that bans code and opens with no prefix counts a comment that names the banned thing
    expect("a code rule with no line prefix is refused; a TEXT_SPAN_RULES rule without one is not, and one with it is",
           [r.split(":")[0] for r in prefix_drift(
               "  - id: bare\n    pattern-regex: '(?<![A-Za-z0-9_])BigInteger\\b'\n"
               "  - id: wiseowl-cobol-no-silent-todo\n    pattern-regex: '(?m)^(?!\\s*///).*//[ \\t]*TODO\\b'\n"
               "  - id: wiseowl-cobol-integer-value-cast-narrowed\n    pattern-regex: '(?m)^" + CODE_PREFIX + "x'\n")],
           ["bare", "wiseowl-cobol-integer-value-cast-narrowed"])
    expect("every TEXT_SPAN_RULES id names a rule of the real invariants.yml",
           sorted(set(TEXT_SPAN_RULES) - set(rule_regexes(config_text))), [])
    # The line controls of Violations.cs, through the rules' real regexes (Python's `re` reads them as PCRE does here), so
    # CI's audits, which have no semgrep, still hold the string / char / comment behavior of the prefix.
    regexes = {rid: re.compile(rx) for rid, rx in rule_regexes(config_text).items()}
    decimal_rule = regexes["wiseowl-cobol-no-decimal"]
    for label, line, want in (
            ("a `//` inside a string literal", 'string url = "http://x"; decimal d = 1;', True),
            ("a `/` char literal", "char s = '/'; decimal d = 1;", True),
            ("a `\"` char literal", "char q = '\"'; decimal d = 1;", True),
            ("a verbatim string ending in a backslash", 'string p = @"C:\\dir\\"; decimal d = 1;', True),
            ("a verbatim string with a doubled quote and `//`", 'string p = @"a ""// b"" c"; decimal d = 1;', True),
            ("a divide-assign before the violation", "x /= 2; decimal d = 1;", True),
            ("the violation alone", "decimal d = 1;", True),
            ("a trailing `//` comment", "int a = 0; // decimal d = 1;", False),
            ("a whole-line `//` comment", "// decimal d = 1;", False),
            ("a `///` doc comment", "/// <c>decimal d = 1;</c>", False),
            ("a comment after a string", 'string s = "a"; // decimal d = 1;', False),
            ("a comment with an unbalanced quote", "int a; // it's \"quoted decimal d = 1;", False)):
        expect(f"no-decimal on {label}", bool(decimal_rule.search(line + "\n")), want)
    expect("raw-code-literal sees an Emit after a `//` inside a string, and not one in a comment",
           [bool(regexes["wiseowl-cobol-raw-diagnostic-code-literal"].search(s + "\n")) for s in
            ('var u = "http://x"; Emit(Severity.Error, "COBOL1234", "m");', '// Emit(Severity.Error, "COBOL1234", "m");')],
           [True, False])
    expect("byte-storage sees a field after a `//` inside a string, and not one in a comment",
           [bool(regexes["wiseowl-cobol-no-persistent-byte-storage"].search(s + "\n")) for s in
            ('var u = "http://x"; byte[] b = new byte[1];', "int a; // byte[] b;")], [True, False])

    ids = ["r1", "r2"]
    expect("every rule's control present, fired on an unread line: no problem",
           unparsed_control_problems(ids, {"r1.cs", "r2.cs"}, {"r1.cs": {"r1": {3}}, "r2.cs": {"r2": {3}}},
                                     {"r1.cs": [(3, 3)], "r2.cs": [(2, 4)]}), [])
    expect("a missing control, a stray file, a rule that does not fire, a hit outside the unread span, and a file read in full "
           "are each a problem naming the rule or file",
           [p.split(":")[0].split(" ")[0] for p in unparsed_control_problems(
               ["r1", "r2", "r3", "r4"], {"r2.cs", "r3.cs", "r4.cs", "x.cs"},
               {"r3.cs": {"r3": {9}}, "r4.cs": {"r4": {3}}}, {"r2.cs": [(1, 1)], "r3.cs": [(3, 3)], "r4.cs": []})],
           ["r1", "r2", "r3", "unparsed/r4.cs", "unparsed/x.cs"])
    src = "a\nb  // FIRES r1\nc  QUIET\nd  QUIET\n"
    expect("a FIRES line the rule misses and a QUIET line any rule hits are problems; the other lines pass",
           line_problems(src, {"r1": set(), "r2": {3}}), ["Violations.cs:2: r1 must fire here and does not",
                                                             "Violations.cs:3: r2 fires on a line that must stay quiet"])
    expect("FIRES and QUIET lines that hold pass", line_problems(src, {"r1": {2}}), [])
    expect("partial_spans lists each unread span with a forward-slashed path",
           partial_spans([{"type": ["PartialParsing", [{"path": "a\\b.cs", "start": {"line": 3}, "end": {"line": 5}}]]},
                          {"type": "Syntax error", "path": "c.cs"}]), [("a/b.cs", 3, 5)])

    partial = {"type": ["PartialParsing", [{"path": "src\\A\\B.cs", "start": {"line": 14, "col": 1}, "end": {"line": 4492, "col": 2}},
                                          {"path": "src\\A\\B.cs", "start": {"line": 5747, "col": 1}, "end": {"line": 5768, "col": 2}}]]}
    whole = {"type": "Syntax error", "path": "src\\A\\C.cs", "message": "Syntax error at line src\\A\\C.cs:1:\n `// Copyright`"}
    timeout = {"type": "Timeout", "message": "rule x timed out"}
    expect("a PartialParsing is counted by span and is not fatal; a whole-file error and a timeout are fatal, by file and message",
           classify_errors([partial, whole, timeout]),
           (["src/A/B.cs:14-4492", "src/A/B.cs:5747-5768"],
            ["src/A/C.cs  Syntax error: Syntax error at line src\\A\\C.cs:1:", "(no file)  Timeout: rule x timed out"]))
    expect("no error names nothing", classify_errors([]), ([], []))
    expect("an unreadable file no exception names, and an exception for a file now read, are both drift",
           exception_drift({"a.cs", "b.cs"}, {"b.cs": "why", "c.cs": "why"}), (["a.cs"], ["c.cs"]))
    expect("every exception names a file under src/ with a reason",
           [p for p, why in WHOLE_FILE_UNREADABLE.items() if not (p.startswith("src/") and why)], [])

    # ---- Check 3: each finding by its identity (DESIGN-landing-pipeline.md section 5.4) -----------------------------
    rule = "wiseowl-cobol-no-biginteger"

    def hit(path: str, source: bytes, line: int, through: bytes = b"BigInteger") -> dict:
        """A semgrep result of `rule` on `line` of `source`, from the line's start through the first `through` (the
        span a code rule's `(?m)^` and CODE_PREFIX match), its offsets in bytes as semgrep prints them."""
        start = sum(len(x) for x in source.splitlines(keepends=True)[:line - 1])
        return {"check_id": f"scripts.semgrep.{rule}", "path": path, "start": {"line": line, "col": 1, "offset": start},
                "end": {"offset": source.index(through, start) + len(through)}, "extra": {"lines": "requires login"}}

    above = "// § ¶ — a comment of the clause\n    private static   BigInteger Pow(int n);\n".encode("utf-8")
    expect("a finding's identity comes from semgrep's own output: the rule its check_id ends with, the path "
           "forward-slashed, and the text between its BYTE offsets (three characters of seven bytes stand before it), each "
           "run of white space one space",
           list(identified([hit("src\\A\\B.cs", above, 2)], {"src/A/B.cs": above}.__getitem__)),
           [Finding(rule, "src/A/B.cs", "private static BigInteger", 1)])
    twice = b"    BigInteger a = BigInteger.Abs(x);\n    int k = 0;\n    BigInteger s = BigInteger.Zero;\n"
    moved = b"// two lines added above\n\n" + twice.replace(b"    ", b"\t\t")

    def found_in(source: bytes, lines: tuple[int, ...]) -> list[Finding]:
        return sorted(identified([hit("src/F.cs", source, n) for n in lines], {"src/F.cs": source}.__getitem__))
    pair = [Finding(rule, "src/F.cs", "BigInteger", 1), Finding(rule, "src/F.cs", "BigInteger", 2)]
    expect("two findings of one rule in one file with one text are told apart by their ordinal in file order, whatever "
           "order the scan lists them in; lines added above them and a new indentation move neither identity",
           (found_in(twice, (1, 3)), found_in(twice, (3, 1)), found_in(moved, (3, 5))), (pair, pair, pair))
    entry = {"rule": rule, "path": "src/F.cs", "match": "BigInteger", "ordinal": 1, "reason": "r"}
    expect("an entry's identity is its rule, path, match and ordinal: its reason is no part of it, and an absent "
           "baseline lists nothing",
           (baseline_identities({"note": "n", "findings": [entry, {**entry, "reason": "reworded"}]}),
            baseline_identities(None)), ([pair[0], pair[0]], []))
    accepted = []
    for label, doc in {"a count per rule": {rule: 17}, "findings that are no list": {"findings": {rule: 1}},
                       "an entry with no ordinal": {"findings": [{k: v for k, v in entry.items() if k != "ordinal"}]},
                       "an ordinal of 0": {"findings": [{**entry, "ordinal": 0}]},
                       "an ordinal that is a boolean": {"findings": [{**entry, "ordinal": True}]},
                       "an empty match": {"findings": [{**entry, "match": ""}]}}.items():
        try:
            baseline_identities(doc)
            accepted.append(label)
        except ValueError:
            pass
    expect("a baseline of any other shape is refused, a count per rule among them", accepted, [])
    elsewhere, fresh = Finding(rule, "src/G.cs", "x", 1), Finding(rule, "src/H.cs", "y", 1)
    expect("check 3: a finding no entry names is new; an entry no finding matches is gone, and so is an entry listed "
           "twice for one finding",
           compare([pair[0], pair[0], elsewhere], [pair[0], fresh]), ([fresh], [pair[0], elsewhere]))
    doc = {"note": "n", "findings": [{**entry, "reason": "kept"}, {**elsewhere._asdict(), "reason": "dropped"}]}
    expect("--update-baseline keeps each entry a finding matches, its reason with it, drops the rest and adds nothing; "
           "with --grow it adds each finding no entry names with the reason given, sorted by identity",
           ([(e["path"], e["ordinal"], e["reason"]) for e in updated(doc, [pair[0], fresh])["findings"]],
            [(e["path"], e["ordinal"], e["reason"]) for e in updated(doc, [fresh, pair[1], pair[0]], "why")["findings"]]),
           ([("src/F.cs", 1, "kept")], [("src/F.cs", 1, "kept"), ("src/F.cs", 2, "why"), ("src/H.cs", 1, "why")]))
    real = BASELINE.read_text(encoding="utf-8")
    expect("the committed baseline is the writer's own text (an --update-baseline at an unchanged tree rewrites "
           "nothing), and each of its entries carries a reason",
           (baseline_text(updated(json.loads(real), baseline_identities(json.loads(real)))) == real,
            [row for row in baseline_rows(json.loads(real)) if not (isinstance(row.get("reason"), str) and row["reason"].strip())]),
           (True, []))

    # THE REPLAY: two branches that each fix one finding of a rule, over the recorded scan (17 no-biginteger findings).
    # Each branch drops its own entry as --update-baseline writes it; plain git merges the two. The control is the same
    # merge of a count per rule: both branches write 16, git takes the one identical edit, and the tree holds 15.
    from scratch_repo import ScratchRepo, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch-repository fixture)
    recorded = json.loads(RECORDED_SCAN.read_text(encoding="utf-8"))
    planted: dict[str, bytearray] = {}
    for r in recorded["results"]:   # each result's recorded text, planted where its offsets point
        start, end = r["start"]["offset"], r["end"]["offset"]
        text = planted.setdefault(str(r["path"]).replace("\\", "/"), bytearray())
        text.extend(b"\n" * max(0, end - len(text)))
        text[start:end] = recorded["spans"][f"{r['path']}:{start}-{end}"].encode("utf-8")

    def read(path: str) -> bytes:
        return bytes(planted[path])
    standing = identified(recorded["results"], read)
    expect("the recorded scan holds 17 findings of no-biginteger, 3 of the bound-node rule and 2 of no-decimal",
           sorted(Counter(f.rule for f in standing).items()),
           [("wiseowl-cobol-bound-node-carries-rendered-text", 3), (rule, 17), ("wiseowl-cobol-no-decimal", 2)])

    def tree_without(*fixed: Finding) -> dict[Finding, dict]:
        """The findings of the tree once `fixed` are gone: the recorded results less theirs, identified afresh."""
        return identified([r for f, r in standing.items() if f not in fixed], read)
    listed_at = "scripts/semgrep/baseline.json"

    def per_rule(found: Iterable[Finding]) -> str:
        return json.dumps(dict(sorted(Counter(f.rule for f in found).items())), indent=2) + "\n"
    repo = ScratchRepo.init(scratch_dir("semgrep-baseline-replay-") / "repo")
    repo.commit("the base: the recorded scan's findings", {listed_at: baseline_text(updated(None, standing, "recorded")),
                                                           "counts.json": per_rule(standing)})
    base = repo.git("rev-parse", "HEAD")

    def fix(branch: str, finding: Finding, with_counts: bool) -> None:
        repo.git("checkout", "-q", "-b", branch, base)
        doc = json.loads((repo.path / listed_at).read_text(encoding="utf-8"))
        tree = tree_without(finding)
        repo.commit(f"fix {finding.match} #{finding.ordinal}", {listed_at: baseline_text(updated(doc, tree)),
                                                               **({"counts.json": per_rule(tree)} if with_counts else {})})

    one = next(f for f in standing if f.path.endswith("/CobolIntrinsics.Text.cs"))
    two = next(f for f in standing if f.match == "private static int DigitCount(BigInteger")
    fix("one", one, True)
    fix("two", two, True)
    repo.git("checkout", "-q", "-b", "merged", "one")
    merged_rc = repo.run("merge", "-q", "--no-ff", "-m", "merge two", "two").returncode
    listed = baseline_identities(json.loads((repo.path / listed_at).read_text(encoding="utf-8")))
    expect("REPLAY: plain git merges the two fixes clean into a baseline that lists 15 no-biginteger findings and "
           "neither fixed one, and the merged tree passes check 3",
           (merged_rc, Counter(f.rule for f in listed)[rule], one in listed or two in listed,
            compare(listed, tree_without(one, two))), (0, 15, False, ([], [])))
    added = b"    private static BigInteger Wide;\n"
    planted["src/WiseOwl.Cobol.Runtime/Values/Numeric/CobolWide.cs"] = bytearray(added)
    after = identified([*tree_without(one, two).values(),
                        hit("src\\WiseOwl.Cobol.Runtime\\Values\\Numeric\\CobolWide.cs", added, 1)], read)
    expect("REPLAY: a new finding after the merge FAILS check 3, named as the one finding the baseline does not list",
           compare(listed, after),
           ([Finding(rule, "src/WiseOwl.Cobol.Runtime/Values/Numeric/CobolWide.cs", "private static BigInteger", 1)], []))
    expect("REPLAY's control: the same merge of a count per rule is clean and reads 16, so the tree's 16 findings with the "
           "new one do not exceed it and the new finding passes",
           (json.loads((repo.path / "counts.json").read_text(encoding="utf-8"))[rule], Counter(f.rule for f in after)[rule]),
           (16, 16))
    group = sorted(f for f in standing if f.match == "BigInteger")
    fix("three", group[0], False)
    fix("four", group[1], False)
    repo.git("checkout", "-q", "-b", "merged-group", "three")
    group_rc = repo.run("merge", "-q", "--no-ff", "-m", "merge four", "four").returncode
    merged = json.loads((repo.path / listed_at).read_text(encoding="utf-8"))
    tree = tree_without(*group)
    expect("an ordinal is a count within its group: two branches that each fix one of CobolEdit.Float.cs's two "
           "`BigInteger` findings each drop the entry of ordinal 2 (the other is renumbered 1), the merge is clean and "
           "lists ordinal 1, check 3 reports it gone, and --update-baseline (the settler, after a merge) drops it",
           (len(group), group_rc, compare(baseline_identities(merged), tree),
            baseline_identities(updated(merged, tree)) == sorted(tree)),
           (2, 0, ([], [group[0]]), True))

    print(f"=== SEMGREP VERIFY SELF-TEST: {'FAIL — ' + str(len(failures)) if failures else 'PASS'} ===")
    return 1 if failures else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
