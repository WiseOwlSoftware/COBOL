#!/usr/bin/env python3
"""test_population.py — did the union of the runs execute EXACTLY the discovered population?
(docs/rearchitecture/DESIGN-test-build-ci.md §3.14.3–3.14.4)

⛔ ONE TOOL FOR EVERY WHOLE-ASSEMBLY RUN. The gate's soundness rests on "every discovered test case ran exactly
once", and three runs asserting it three different ways, or not at all, would not hold it: CI summing each shard's
`Total:` line against a `grep -c` of the listing cannot see a dropped case offset by one that ran twice,
and a battery accepting any `Passed!` line with exit 0 checks nothing. Its callers are the
battery (`scripts/battery.sh` PHASE 1, every gated assembly) and CI's `ci-gate` job (each platform's weighted
shards' trx files, per assembly); the gate (scripts/gate.py) calls `list_population` and `check` per
assembly over its host's trx.

THE QUESTION, answered as multisets of display names:
  population  `dotnet test --list-tests` — vstest DISCOVERY, which never calls the executor and so cannot see an
              in-assembly leg filter. Listed by THIS tool in a scrubbed environment (below), so an environment
              that narrows the run cannot narrow the population it is checked against.
  executed    the union of the trx files' TEST DEFINITIONS (`<UnitTest name>`, one per discovered case that
              executed). NOT the result names: xunit lists a theory whose data it cannot serialize as ONE case and
              then reports one result per row, so Unit's results carry names `--list-tests` never printed while
              its definitions equal the listing exactly (evidence `impact-map-pb1708/b8`).
  NEVER RAN   a listed name short in the definitions — red, each named (NOT RUN instead when the caller says the
              run stopped early: the verdict is RED/INCOMPLETE either way);
  RAN TWICE   a listed name over — red, named (two shards whose filters overlap);
  NOT IN THE POPULATION  a definition the listing never printed — red, named (a trx from another build or
              assembly);
  RAN ON THE WRONG LEG  a case of a one-leg family (tests/_shared/one-leg-families.json, scripts/one_leg_families.py) that
              ran on the leg the family is NOT declared for (`--assembly A --leg OS`) — red, named; such a
              family's cases are no NEVER RAN on that leg, and the verdict line counts how many the leg exempted;
  skipped     a definition with no Passed or Failed result (a `[Fact(Skip)]` is NotExecuted) — counted on the
              line, never as ran.
A run that stopped early (a fail-fast stop) still answers RAN TWICE and NOT IN THE POPULATION:
only NEVER RAN depends on the run having finished (`Population.defective`).

⛔ ONE SPELLING. The two sides do NOT spell a display name the same way. xunit's argument formatter
writes a string argument with C escapes (`\\\\`, `\\"`, `\\n`, a C0 control as `\\x01`, a LONE surrogate as `\\xd800`)
and leaves every other character literal, a supplementary-plane one included; `--list-tests` prints that name as
UTF-8. The trx logger then rewrites every UTF-16 code unit outside XML's character range `[^\\x09\\x0A\\x0D\\x20-\\uD7FF
\\uE000-\\uFFFD]` as `\\u` and four lowercase hex digits (Microsoft.VisualStudio.TestPlatform.Extensions.Trx.TestLogger,
`RemoveInvalidXmlChar`), so a supplementary character, a valid surrogate PAIR, reaches the trx as the twelve
characters `\\ud834\\udd5e`. Every comparison of a listed or in-process name with a trx name therefore goes through
`trx_spelling`, that rewrite stated once: it is what the logger does, so a case always meets itself, and it is the identity on a trx name. It cannot
be inverted (the logger escapes no backslash), so two listed names it maps to one spelling are an ERROR the check
names, never a silent merge; an xunit string argument holding the literal text `\\ud834` is listed as `\\\\ud834` and
stays distinct from the character.

⛔ THE SCRUB (DESIGN-test-build-ci.md §3.14.3). Three channels can make a whole-assembly `dotnet test` run a PART of its assembly while
exiting 0, and every one of them is an ENVIRONMENT variable:
  WISEOWL_COBOL_GATE_*     the gate's own channels to a test host (`WISEOWL_COBOL_GATE_FIRST`, the classes its orderer
                           runs first; scripts/gate_host.py `FIRST_CLASSES`; and `WISEOWL_COBOL_GATE_ONLY`, the cases a
                           re-gate of a measured tree still has to run, `ONLY_CASES`, whose passes `check` composes
                           through its `carried`): only the gate may hand them to a host;
  VSTest*                  MSBuild imports every environment variable as a property, and the VSTest target reads
                           `VSTestTestCaseFilter`, `VSTestSetting`, `VSTestListTests`, … — MEASURED:
                           `VSTestTestCaseFilter=FullyQualifiedName~Snapshot` narrowed Characterization from 33
                           cases to 31, in the run AND in `--list-tests`, exit 0;
  RunSettingsFilePath      the same channel through the Test SDK's run-settings property (MEASURED: a runsettings
                           file carrying a TestCaseFilter narrowed the listing to 31 the same way);
  WISEOWL_COBOL_SHARD      CI's weighted shards: the test framework runs only shard k of N. The one
                           variable a workflow may set, and only one that also runs `check` over its shards' trx
                           (`ci-gate`), which is what makes the narrowing a division and never a loss.
Because the VSTest channel narrows DISCOVERY too, a population listed in the caller's environment would be blind
to it — which is why the listing here always runs scrubbed. `is_scrubbed` is the ONE statement of the rule;
python callers pass `env=scrubbed_env()`, every other caller runs `python scripts/test_population.py scrubbed
dotnet test …`, and `audit-callers` (arm 6, run over the real tree by the self-test) is red on a `dotnet test` under `scripts/` that
does neither, or on a CI workflow that SETS a scrubbed variable (a GitHub-hosted job's environment is exactly
what the workflow declares, so a workflow that sets none is scrubbed by construction).

Usage:
  python scripts/test_population.py check --label L (--project P [--configuration C] [--save-listing F]
                                                     | --listing F [F …]) --trx T [T …] [--stopped-early] [--method M]
                                                     [--assembly A --leg OS]   (the one-leg families of the other leg must not run)
  python scripts/test_population.py list --project P [--configuration C] --out F
  python scripts/test_population.py scrubbed <command> [args …]
  python scripts/test_population.py audit-callers
  python scripts/test_population.py --self-test

Several `--listing` files (one per CI shard) must be identical — the shards ran one build — or the check is an
ERROR. exit 0 EXACT · 1 RED (never ran / ran twice / not in the population / stopped early) · 2 the check could
not run (a missing or unparsable input, an empty population, listings that disagree): an error, never a finding.
"""

from __future__ import annotations

import argparse
import ast
import json
import os
import re
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
from collections import Counter, defaultdict
from dataclasses import dataclass, field
from typing import NamedTuple
from pathlib import Path
from standard_streams import ensure_utf8
import one_leg_families

REPO = Path(__file__).resolve().parent.parent
LISTED_MARK = "The following Tests are available:"
LISTED_LINE = re.compile(r"^ {4}\S")
TRX_NS = "{http://microsoft.com/schemas/VisualStudio/TeamTest/2010}"
RAN_OUTCOMES = frozenset({"Passed", "Failed"})
RC_EXACT, RC_RED, RC_ERROR = 0, 1, 2

#: THE GATED ASSEMBLIES — every whole-population run's test projects, by the key the gate, the weights file and CI's
#: shards name them with (the test assembly's name without `WiseOwl.Cobol.Tests.`), in the order the gate starts their
#: hosts. Their ONE statement is the targets file (scripts/build_targets.json: each target's `assembly` and `project`,
#: in its order), read here so no second list can drift from it (kb/Work PB5230).
GATED_ASSEMBLIES = {t["assembly"]: t["project"].rstrip("/") for t in json.loads(
    (REPO / "scripts" / "build_targets.json").read_text(encoding="utf-8"))["targets"].values() if t.get("kind") == "test"}

#: CI's weighted shards (tests/_shared/Gate/GateShard.cs `GateShard`): the one narrowing a WORKFLOW may set,
#: because the workflow that sets it checks its shards' union with `check` (`audit_callers` holds it to that).
SHARD = "WISEOWL_COBOL_SHARD"
_SCRUBBED_PREFIXES = ("WISEOWL_COBOL_GATE_", "VSTEST")
_SCRUBBED_NAMES = frozenset({"RUNSETTINGSFILEPATH", SHARD})


class PopulationError(Exception):
    """The check could not run — a missing observation, never a negative one (exit 2)."""


class UnreadableTrx(PopulationError):
    """A trx file that cannot be read or is not a trx file: it names the file (`path`), so a caller that keeps the
    evidence (the gate driver) and a reader of the message both know which one."""

    def __init__(self, path: str | Path, why: str):
        super().__init__(f"{path}: {why}")
        self.path = Path(path)


def is_scrubbed(name: str) -> bool:
    """THE scrub rule: may this environment variable narrow a `dotnet test` run? Case-insensitive, because both
    the Windows environment and MSBuild property names are."""
    upper = name.upper()
    return upper.startswith(_SCRUBBED_PREFIXES) or upper in _SCRUBBED_NAMES


def scrubbed_env(base: dict[str, str] | None = None) -> dict[str, str]:
    """`base` (default: this process's environment) without every variable `is_scrubbed` names. A caller that
    must add variables of its own merges them over the result: `{**scrubbed_env(), "X": "1"}`."""
    return {k: v for k, v in (os.environ if base is None else base).items() if not is_scrubbed(k)}


#: THE PRODUCT'S OWN ENVIRONMENT VARIABLES: what the compiler, the runtime and the CLI read
#: (WISEOWL_COBOL_SORT_MEMORY, _KEYCHECK, _CLOCK, WISEOWL_COBOL_COLLATION_DIR, WISEOWL_COBOL_CLDR_DIR, …, and the
#: compiled-program cache's switch). A test that needs one sets it itself; the operator's shell never reaches a test host
#: or the capture.
PRODUCT_PREFIXES = ("COBOL", "WISEOWL_COBOL_")


def product_clear_env() -> dict[str, str]:
    """THE ONE ENVIRONMENT every test host and the program differential's capture start from: the scrubbed environment
    (`scrubbed_env`) less every product variable (PRODUCT_PREFIXES), so a pass, whole or per case, never stands for a
    run under an environment its key does not name."""
    return {k: v for k, v in scrubbed_env().items() if not k.upper().startswith(PRODUCT_PREFIXES)}


def test_host_env() -> dict[str, str]:
    """THE ENVIRONMENT EVERY `dotnet test` STARTS IN: the gate's hosts, its settlers and `pipeline run`'s cases
    alike, `product_clear_env` in English (vstest's markers are read). A caller adds its own channels over it."""
    return {**product_clear_env(), "DOTNET_CLI_UI_LANGUAGE": "en"}


#: The calls that hand a `dotnet test` the scrubbed environment: `scrubbed_env` and the two built on it above.
SCRUBBERS = frozenset({"scrubbed_env", "product_clear_env", "test_host_env"})
#: THE COMMAND JUDGES: code that receives commands as DATA and decides whether one may run (the PreToolUse hooks, the
#: run rule they read and the run rule's cases), so a `dotnet test` it quotes is never a run of one.
COMMAND_JUDGES = ("scripts/hooks/", "scripts/pipeline/run_rule.py", "scripts/selftests/pipeline/run_rule/")


# ── the one spelling ─────────────────────────────────────────────────────────────────────────


#: XML 1.0's character range, the one the trx logger keeps (`RemoveInvalidXmlChar`), stated ONCE and as escapes (a tool
#: that
#: decodes the escapes it is handed would write the literal characters U+D7FF, U+E000 and U+FFFD into this file).
#: `_IS_XML` and `_NOT_XML` are both derived from it. A Python str holds code points, so a
#: supplementary character (above U+FFFF) is in neither the range nor `_IS_XML`, and `_NOT_XML` matches it. One
#: compiled search finds the few names that need the rewrite, where a per-character test of every name costs each gate
#: the whole population.
XML_RANGE = "\\t\\n\\r\\x20-\\ud7ff\\ue000-\\ufffd"
_IS_XML = re.compile(f"[{XML_RANGE}]")
_NOT_XML = re.compile(f"[^{XML_RANGE}]")


def trx_spelling(name: str) -> str:
    """`name` as the trx logger writes it: every UTF-16 code unit outside XML's character range becomes `\\u` and four
    lowercase hex digits, a supplementary character as its two surrogates (the module docstring, ONE SPELLING). The
    identity on a name read from a trx."""
    if not _NOT_XML.search(name):
        return name
    out = []
    for c in name:
        cp = ord(c)
        if _IS_XML.match(c):
            out.append(c)
        elif cp > 0xFFFF:
            cp -= 0x10000
            out.append(f"\\u{0xD800 + (cp >> 10):04x}\\u{0xDC00 + (cp & 0x3FF):04x}")
        else:
            out.append(f"\\u{cp:04x}")
    return "".join(out)


def spelled_as_trx(names: Counter, source: str) -> Counter:
    """A multiset of listed names in the trx's spelling. Two distinct names the logger spells alike cannot be told
    apart by any trx, so they are an ERROR that names both, never one merged count."""
    spelled: Counter = Counter()
    first: dict[str, str] = {}
    for name, n in names.items():
        key = trx_spelling(name)
        if first.setdefault(key, name) != name:
            raise PopulationError(f"{source}: two listed names are one name in a trx ({first[key]!r} and {name!r} are "
                                  f"both written {key!r}) — no trx can tell which of them ran")
        spelled[key] += n
    return spelled


# ── the population ────────────────────────────────────────────────────────────────────────────────────────────


def parse_listing(text: str, source: str) -> Counter:
    """The display names a `dotnet test --list-tests` output lists, as a multiset (xunit truncates long theory
    arguments with `···`, so one name can cover several rows).

    ⛔ ONE LINE RULE WITH THE RETRY FILE: a listed name is written whole as one line
    of a retry file (`gate_legs.Legs.plan`, ONLY_CASES), which the host reads with .NET's `File.ReadAllLines` and
    matches by its exact display name (tests/_shared/Gate/GateOnly.cs `GateOnly`). That reader breaks a line at `\\n`, `\\r`
    and `\\r\\n` only, so a listing line is too: never `str.splitlines`, which also breaks at U+0085, U+2028, U+2029,
    `\\v`, `\\f` and U+001C-U+001E and would turn one display name holding one of them into two names that never run. A
    name holding a carriage return of its own could not survive a retry file's line, so it is refused, named."""
    if LISTED_MARK not in text:
        raise PopulationError(f"{source}: no `{LISTED_MARK}` line — not a `dotnet test --list-tests` output")
    lines = [line.removesuffix("\r") for line in text.split(LISTED_MARK, 1)[1].split("\n")]
    if broken := [line for line in lines if "\r" in line and LISTED_LINE.match(line)]:
        raise PopulationError(f"{source}: listed name(s) holding a carriage return, which no retry file line can carry: "
                              + "; ".join(repr(b[4:])[:120] for b in broken[:3]))
    return Counter(line[4:] for line in lines if LISTED_LINE.match(line))


def list_population(project: str | Path, configuration: str | None = None,
                    cwd: str | Path = REPO, handed: dict[str, str] | None = None, built: str | Path | None = None,
                    **spawn) -> tuple[Counter, str]:
    """Discover `project`'s population with `--list-tests`, scrubbed, in English. Returns (names, raw output).
    `handed`: the generated outputs the gate hands the project's host (kb/Work PB5231; gate_generated.py `Generations.handed`), set after
    the scrub, so discovery reads the suite the host will run. `spawn` is extra `subprocess` keyword arguments: a
    gate-slot holder passes `**slot.spawn_kwargs()`, so the listing runs inside the cap like every other child of the
    holder (DESIGN §3.14.6). `built`: the project's BUILT assembly: the listing then starts on the dll, so
    no MSBuild evaluation of the project runs (about 2 to 4 s of CPU a start); `project` still names it in a failure."""
    cmd = ["dotnet", "test", str(built), "--list-tests"] if built is not None else ["dotnet", "test", str(project), "--no-build", "--list-tests"]
    if configuration:
        cmd += ["--configuration", configuration]
    # The caller's `env` (a slot holder's, say) is scrubbed like any other: nothing may narrow the population.
    env = {**scrubbed_env(spawn.pop("env", None)), "DOTNET_CLI_UI_LANGUAGE": "en", **(handed or {})}
    proc = subprocess.run(cmd, cwd=cwd, capture_output=True, env=env, **spawn)
    try:
        # STRICT: a mis-decoded name would read as NEVER RAN beside a NOT IN THE POPULATION twin.
        text = proc.stdout.decode("utf-8")
    except UnicodeDecodeError as e:
        raise PopulationError(f"{project}: the listing is not UTF-8 ({e})") from e
    if proc.returncode != 0 or LISTED_MARK not in text:
        tail = (text + proc.stderr.decode("utf-8", "replace")).strip()[-1500:]
        raise PopulationError(f"{project}: `--list-tests` failed (exit {proc.returncode}) — build the solution "
                              f"first, it runs --no-build:\n{tail}")
    return parse_listing(text, str(project)), text


def of_method(listed: Counter, method: str) -> Counter:
    """The listed cases of the test method named `method` (a display name's segment after its last `.` before its
    first `(`): the population of a run filtered `FullyQualifiedName~<method>` where the method name is unique in the
    assembly, as INV-1-strong's NistProgram_MatchesGolden is."""
    return Counter({n: c for n, c in listed.items() if n.split("(", 1)[0].rsplit(".", 1)[-1] == method})


def read_listings(paths: list[str]) -> Counter:
    """One population from one or more saved listings — which must agree: the runs came from one build."""
    listed: Counter | None = None
    first = ""
    for p in paths:
        try:
            names = parse_listing(Path(p).read_text(encoding="utf-8"), p)
        except (OSError, UnicodeDecodeError) as e:
            raise PopulationError(f"{p}: cannot read the listing ({e})") from e
        if listed is None:
            listed, first = names, p
        elif names != listed:
            raise PopulationError(f"LISTINGS DISAGREE: {p} and {first} differ by "
                                  f"{sum(((names - listed) + (listed - names)).values())} name(s) — the trx "
                                  "files do not come from one build")
    if listed is None:
        raise PopulationError("no listing given")
    return listed


# ── the executed set ──────────────────────────────────────────────────────────────────────────────────────────


@dataclass(frozen=True)
class TrxCases:
    definitions: Counter   # every <UnitTest name> — one per discovered case that executed
    skipped: Counter       # the definitions with no Passed or Failed result


def trx_root(path: str | Path) -> ET.Element:
    """THE ONE READER of a trx file: its root element, or an `UnreadableTrx` that names the file. Every
    consumer of a trx under scripts/ (the population check's `read_trx`, the gate's `red_classes`,
    the profiler) reads through it, so none can fail with a parse error that names no file."""
    try:
        root = ET.parse(path).getroot()
    except (OSError, ET.ParseError) as e:
        raise UnreadableTrx(path, f"cannot read the trx ({e})") from e
    if root.tag != TRX_NS + "TestRun":
        raise UnreadableTrx(path, f"not a trx file (root element {root.tag})")
    return root


def _red_definitions(paths: list[str | Path]):
    """Every `<UnitTest>` definition in these trx files one of whose results Failed (red_classes, red_cases). A file that
    cannot be read raises `UnreadableTrx` naming it."""
    for path in paths:
        root = trx_root(path)
        failed = {r.get("testId", "") for r in root.iter(TRX_NS + "UnitTestResult") if r.get("outcome") == "Failed"}
        yield from (u for u in root.iter(TRX_NS + "UnitTest") if u.get("id", "") in failed)


def red_classes(paths: list[str | Path]) -> set[str]:
    """THE CLASSES WITH A RED CASE in these trx files: the `className` of the test method of every
    definition one of whose results Failed — the spelling the weights file, the shards and the gate's orderer use
    (tests/_shared/Gate/GateShard.cs `GateShard.ClassOf`). A file that cannot be read raises `UnreadableTrx` naming it."""
    classes: set[str] = set()
    for u in _red_definitions(paths):
        method = u.find(TRX_NS + "TestMethod")
        if method is not None and method.get("className"):
            classes.add(method.get("className"))
    return classes


def red_cases(paths: list[str | Path]) -> set[str]:
    """THE RED CASES in these trx files, by the definition's `name` (the spelling `read_trx` counts, so a merge-queue
    red is compared case by case with a local gate's record: the landing lane's classification). A file
    that cannot be read raises `UnreadableTrx` naming it."""
    return {u.get("name", "") for u in _red_definitions(paths)}


#: The elements of a result's `<Output>` whose text a failure's judgement reads (`failed_texts`).
_FAILURE_TEXT_TAGS = frozenset(TRX_NS + t for t in ("Message", "StackTrace", "StdOut", "StdErr"))


def _failed_results(paths: list[str | Path]):
    """Every Failed `<UnitTestResult>` in these trx files, with its definition's `name` (`red_cases`' spelling). A file
    that cannot be read raises `UnreadableTrx` naming it."""
    for path in paths:
        root = trx_root(path)
        names = {u.get("id", ""): u.get("name", "") for u in root.iter(TRX_NS + "UnitTest")}
        for r in root.iter(TRX_NS + "UnitTestResult"):
            if r.get("outcome") == "Failed":
                yield names.get(r.get("testId", ""), r.get("testName", "")), r


def failed_texts(paths: list[str | Path]) -> dict[str, str]:
    """EVERY FAILED CASE'S TEXT in these trx files, by the definition's `name` (`red_cases`' spelling):
    each Failed result's error message, stack trace and standard output and error, joined; a case failed in several
    results keeps every text. What `host_resources.judge` reads to tell a host's resource exhaustion from a test red. A
    file that cannot be read raises `UnreadableTrx` naming it."""
    texts: dict[str, list[str]] = defaultdict(list)
    for name, r in _failed_results(paths):
        out = r.find(TRX_NS + "Output")
        parts = [] if out is None else [e.text for e in out.iter() if e.text and e.tag in _FAILURE_TEXT_TAGS]
        texts[name].append("\n".join(parts))
    return {n: "\n".join(t) for n, t in texts.items()}


#: An xunit assertion's own first line (`Assert.Equal() Failure: Values differ`): it names the assertion that failed and,
#: after the colon, in what way; what it compared is on the lines under it (`_COMPARED`). An assertion given a message
#: starts with that message, and an exception with its type and its message. `Assert.True()` and `Assert.False()` have no
#: way to give (`Assert.True() Failure`): the lines under them only restate the header (`Expected: True`).
_ASSERTION_HEADER = re.compile(r"Assert\.\w+\(\) Failure(?P<how>: \S)?")
#: A line under an assertion's header that says what it compared: a label of words and a colon, then the value
#: (`Expected: 1`, `Actual:   2`, `Collection: [1, 2, 3]`, `Not found:  4`). xunit pads each value with spaces to
#: align the lines. An `Assert.All` lists each item that failed, its index before the label (`[1]: Item:  2`, padded to
#: the width of the widest index), then the item's `Error:`, the message of the assertion that failed on it.
_COMPARED = re.compile(r"(?P<item>\[\d+\]: +)?[A-Z][a-z]*(?: [a-z]+)*:(?: |$)")
#: The line xunit draws above or below the lines of a comparison, an arrow at the column of the first difference
#: (`↓ (pos 3)`): a line of the comparison's own, which says nothing the lines it points at do not.
_POSITION_MARK = re.compile(r"[↓↑]")
#: A string xunit quotes (`"a  b"`, its escapes included) or a run of spaces outside one: a run outside a string is
#: padding, and one inside is the string's own.
_PADDING = re.compile(r'("(?:\\.|[^"\\])*")| {2,}')
#: What joins the header and the lines under it in the one line a cause is.
_JOIN = " | "
#: The exceptions that only carry another. xunit writes each exception an exception carries on a line of its own,
#: `---- <type> : <message>`, with one more `----` for each level.
_CARRIERS = frozenset({"System.AggregateException", "System.TypeInitializationException",
                       "System.Reflection.TargetInvocationException"})
#: The most characters of a cause a verdict line carries (`failure_cause`).
CAUSE_CHARS = 400


def _cut(text: str, room: int) -> str:
    """`text` cut to `room` characters, an ellipsis in the place of the rest."""
    return text if len(text) <= room else text[:room - 1] + "…"


def _share(lengths: list[int], room: int) -> list[int]:
    """`room` characters shared out fairly among lines of these lengths: a line no longer than its share keeps its whole
    length, and what it leaves is shared equally by the longer ones, so every line keeps its start."""
    shares = [0] * len(lengths)
    for served, i in enumerate(sorted(range(len(lengths)), key=lengths.__getitem__)):
        shares[i] = min(lengths[i], room // (len(lengths) - served))
        room -= shares[i]
    return shares


def _compared(header: str, below: list[str]) -> str | None:
    """THE CAUSE OF AN ASSERTION whose header says in what way it failed and whose next lines say what it compared: the
    header and the lines of `below` that follow it directly (`_COMPARED`, the position marks among them left out; the run
    ends at the first line of another kind, a carried exception's `----` line among them, and before the second item an
    `Assert.All` lists: the first item that failed names the cause), each with its padding collapsed (`_PADDING`),
    joined into one line (`_JOIN`) and cut to CAUSE_CHARS so that the start of every line is kept (`_share`). None when
    no line follows the header that says what it compared."""
    compared: list[str] = []
    items = 0
    for line in below:
        if _POSITION_MARK.match(line):
            continue
        label = _COMPARED.match(line)
        items += bool(label and label["item"])
        if not label or items > 1:
            break
        compared.append(line)
    if not compared:
        return None
    lines = [_PADDING.sub(lambda m: m[1] or " ", line) for line in (header, *compared)]
    shares = _share([len(line) for line in lines], CAUSE_CHARS - len(_JOIN) * (len(lines) - 1))
    return _JOIN.join(_cut(line, share) for line, share in zip(lines, shares))


def failure_cause(message: str) -> str | None:
    """THE CAUSE A FAILED CASE'S OWN ERROR MESSAGE NAMES: its first line, or, when that line is an exception that only
    carries another (`_CARRIERS`), the first line of the one it carries; for an assertion's header
    (`_ASSERTION_HEADER`), which says in what way it failed and not what it compared, that header with the lines under it
    that say what the assertion compared (`_compared`). None when the message is empty, or when its assertion's header
    stands alone: with no way given, or with no line under it that says what was compared. At most CAUSE_CHARS
    characters."""
    lines = [line.strip() for line in message.splitlines() if line.strip()]
    for i, line in enumerate(lines):
        if i and not line.startswith("----"):   # the carrier's own message past its first line
            continue
        text = line.lstrip("-").strip()
        if text.partition(" : ")[0] in _CARRIERS:
            continue
        if header := _ASSERTION_HEADER.match(text):
            return _compared(text, lines[i + 1:]) if header["how"] else None
        return _cut(text, CAUSE_CHARS)
    return None


def failure_causes(paths: list[str | Path]) -> dict[str, str]:
    """EACH FAILED CASE'S OWN NAMED CAUSE in these trx files (`failure_cause` of the error message of its first Failed
    result that names one), by the definition's `name`; a case whose messages name none is absent. What the preflight's
    verdict says it observed (`gate_legs.read_preflight`). A file that cannot be read raises `UnreadableTrx` naming
    it."""
    causes: dict[str, str] = {}
    for name, r in _failed_results(paths):
        message = r.find(f"{TRX_NS}Output/{TRX_NS}ErrorInfo/{TRX_NS}Message")
        if name not in causes and message is not None and (cause := failure_cause(message.text or "")):
            causes[name] = cause
    return causes


# ── RED AT THE PREVIOUS GATE MEANS ANY HOST'S: the sources of the first classes ──────
#: ⛔ EVERY LIVE TOOL THAT WRITES TEST RESULTS (a trx file) INTO A WORKTREE IS ONE ROW HERE: the results directory it
#: writes, relative to the worktree (None: it writes none there), and what the gate takes from it (scripts/gate_legs.py `Legs.first`).
#: The self-test holds this table equal to the live tools that write a trx file (`audit-trx-writers` over the real tree),
#: so a new writer is classified here or the self-test is red.
TRX_WRITERS: dict[str, tuple[str | None, str]] = {
    "scripts/gate_host.py": ("TestResults/build-local", "the previous run (`Gate.previous_run`): its red classes run first"),
    "scripts/linux-gate.sh": ("TestResults/linux-gate", "the hand-run Linux gate's newest run: its red classes run first"),
    "scripts/battery.sh": (None, "none: the battery runs in its own detached worktree at a batch head, never a gate "
                                 "of a branch"),
}
LINUX_GATE_RESULTS = Path(TRX_WRITERS["scripts/linux-gate.sh"][0])
#: What makes a live tool a trx writer: the vstest logger argument naming the trx file (split here, so this file's own
#: mention is the one its row explains).
TRX_LOGGER_MARK = "trx;" + "LogFileName="


def audit_trx_writers(repo: Path) -> tuple[list[str], list[str]]:
    """(the live tools that write a trx file, each with its TRX_WRITERS row; the offenders): a writer with no row, a row
    whose tool is gone or writes no trx file, and a row whose results directory its tool never names."""
    import live_tools  # noqa: PLC0415  (only the audit reads the live tools)
    writers = [f for f in live_tools.tracked(repo)
               if TRX_LOGGER_MARK in (repo / f).read_text(encoding="utf-8", errors="replace")]
    seen = [f"  writer  {f}  {TRX_WRITERS[f][0] or '-'}  {TRX_WRITERS[f][1]}" for f in writers if f in TRX_WRITERS]
    bad = [f"  {f}: writes a trx file and has no row in test_population.TRX_WRITERS — say whether its red classes run first at "
           f"the next gate" for f in writers if f not in TRX_WRITERS]
    for f, (results, _) in sorted(TRX_WRITERS.items()):
        if f not in writers:
            bad.append(f"  {f}: a TRX_WRITERS row, but no tracked live tool of that name writes a trx file")
        elif results is not None and results not in (repo / f).read_text(encoding="utf-8", errors="replace"):
            bad.append(f"  {f}: its row says it writes {results}/, which it never names")
    return seen, bad
#: ⛔ ONE READER OF A TRX FILE: `trx_root`, which names the file it cannot read. A live tool that names
#: the trx schema and imports an XML parser is a second reader, and it fails with a parse error that names no file (the
#: gate planner did, and so did the profiler). Both marks are built from parts, so this file's own audit is not a hit.
TRX_READER = "scripts/test_population.py"
TRX_SCHEMA_MARK = "Team" + "Test/2010"
XML_PARSER_RE = re.compile("Element" + "Tree|mini" + "dom|l" + "xml|xml[.]sax|from" + "string")


def audit_trx_readers(repo: Path = REPO) -> tuple[list[str], list[str]]:
    """(the live tools that name the trx schema, each marked reader or not; the offenders): every live tool that names the
    trx schema AND imports an XML parser, other than TRX_READER, reads a trx file itself."""
    import live_tools  # noqa: PLC0415  (only the audit reads the live tools)
    seen, bad = [], []
    for f in live_tools.tracked(repo, (".py", ".sh", ".ps1")):
        text = (repo / f).read_text(encoding="utf-8", errors="replace")
        if TRX_SCHEMA_MARK not in text:
            continue
        parses = XML_PARSER_RE.search(text) is not None
        seen.append(f"  trx-schema  {f}  {'parses XML' if parses else 'no XML parser'}")
        if parses and f != TRX_READER:
            bad.append(f"  {f}: names the trx schema and imports an XML parser, so it reads a trx file itself — read "
                       f"it through {TRX_READER}'s trx_root (the one reader, which names a file it cannot read)")
    if not any(TRX_READER in line and "parses XML" in line for line in seen):
        bad.append(f"  {TRX_READER}: the one trx reader is not seen — the audit is broken, not the tree clean")
    return seen, bad


def read_trx(path: str | Path) -> TrxCases:
    root = trx_root(path)
    outcomes: dict[str, set[str]] = defaultdict(set)
    for r in root.iter(TRX_NS + "UnitTestResult"):
        outcomes[r.get("testId", "")].add(r.get("outcome", ""))
    definitions, skipped = Counter(), Counter()
    for u in root.iter(TRX_NS + "UnitTest"):
        name = u.get("name", "")
        definitions[name] += 1
        if not outcomes[u.get("id", "")] & RAN_OUTCOMES:
            skipped[name] += 1
    return TrxCases(definitions, skipped)


def passed_cases(paths: list[str | Path]) -> Counter:
    """THE CASES THESE TRX FILES PASSED, by definition name in the trx's own spelling (kb/Work PB5099): a definition
    with at least one Passed result and no Failed one. A failed case, a harness non-observation (a Failed result) and a
    skipped one (NotExecuted: no Passed) are NOT passes, so a re-gate runs them again. A file that cannot be read raises
    `UnreadableTrx` naming it."""
    passed: Counter = Counter()
    for path in paths:
        root = trx_root(path)
        outcomes: dict[str, set[str]] = defaultdict(set)
        for r in root.iter(TRX_NS + "UnitTestResult"):
            outcomes[r.get("testId", "")].add(r.get("outcome", ""))
        for u in root.iter(TRX_NS + "UnitTest"):
            seen = outcomes[u.get("id", "")]
            if "Passed" in seen and "Failed" not in seen:
                passed[u.get("name", "")] += 1
    return passed


def failed_results(path: str | Path) -> int:
    """HOW MANY RESULTS THIS TRX RECORDS AS Failed (kb/Work PB5099): the count a host's own `Failed!  - Failed: N` verdict
    line must equal when its red is fully explained by the cases the trx names; a file that cannot be read raises
    `UnreadableTrx` naming it."""
    return sum(r.get("outcome") == "Failed" for r in trx_root(path).iter(TRX_NS + "UnitTestResult"))


def not_passed(listed: Counter, passed: Counter) -> dict[str, int]:
    """THE CASES A RETRY RUNS (kb/Work PB5099): the listed names (as `--list-tests` prints them) that `passed` (trx
    spelling, `passed_cases`) does not cover, each with how many of its listed cases are left. A name run at all runs
    every case of it, so a retry file carries the name once."""
    left: dict[str, int] = {}
    pool = Counter(passed)
    for name in sorted(listed):
        spelled = trx_spelling(name)
        covered = min(listed[name], pool[spelled])
        pool[spelled] -= covered
        if listed[name] > covered:
            left[name] = listed[name] - covered
    return left


# ── the check ─────────────────────────────────────────────────────────────────────────────────────────────────


@dataclass(frozen=True)
class Population:
    label: str
    discovered: int
    ran: int
    skipped: int
    trx_files: int
    never_ran: Counter
    ran_twice: Counter
    not_listed: Counter
    stopped_early: bool
    #: Cases an earlier run of the same tree passed and this check counts as ran (`check`'s `carried`, kb/Work PB5099).
    carried: int = 0
    #: ONE-LEG FAMILIES: the listed cases of the families declared for the OTHER leg, which this leg's
    #: shards must not run (`exempted`, their count; `exempt_leg`, the leg the check was told it is), and any of them that
    #: did run, RAN ON THE WRONG LEG (red).
    exempted: int = 0
    exempt_leg: str = ""
    wrong_leg: Counter = field(default_factory=Counter)

    @property
    def exact(self) -> bool:
        return not (self.never_ran or self.ran_twice or self.not_listed or self.wrong_leg or self.stopped_early)

    @property
    def defective(self) -> bool:
        """A finding whether or not the run finished: a case twice, a name the listing never printed, or (a finished
        run only) a case that never ran. A stopped run's remainder is NOT RUN, its own verdict and no defect; the rest
        is: a gate that prints NOT IN THE POPULATION is never GREEN."""
        return bool(self.ran_twice or self.not_listed or self.wrong_leg or (self.never_ran and not self.stopped_early))

    def verdict_line(self) -> str:
        tally = (f"{self.ran:,}/{self.discovered:,} cases ran (skipped {self.skipped:,}"
                 + (f", {self.carried:,} carried from earlier runs of this tree" if self.carried else "")
                 + f") across {self.trx_files} trx"
                 + (f"; {self.exempted:,} cases exempt on the {self.exempt_leg} leg (one-leg families)" if self.exempted else ""))
        if self.exact:
            return f"=== POPULATION {self.label}: EXACT — {tally} ==="
        parts = [f"{sum(self.never_ran.values()):,} "
                 + ("NOT RUN (the run stopped early)" if self.stopped_early else "NEVER RAN")] if self.never_ran else []
        if self.ran_twice:
            parts.append(f"{sum(self.ran_twice.values()):,} RAN TWICE")
        if self.not_listed:
            parts.append(f"{sum(self.not_listed.values()):,} NOT IN THE POPULATION")
        if self.wrong_leg:
            parts.append(f"{sum(self.wrong_leg.values()):,} RAN ON THE WRONG LEG ({self.exempt_leg})")
        head = "RED/INCOMPLETE" if self.stopped_early else "RED"
        return f"=== POPULATION {self.label}: {head} — {' · '.join(parts) or 'the run stopped early'} — {tally} ==="

    def report(self) -> list[str]:
        lines = [self.verdict_line()]
        tag = "NOT RUN" if self.stopped_early else "NEVER RAN"
        for label, names in ((tag, self.never_ran), ("RAN TWICE", self.ran_twice),
                             ("NOT IN THE POPULATION", self.not_listed), ("RAN ON THE WRONG LEG", self.wrong_leg)):
            for name in sorted(names):
                lines.append(f"  {label:<21} x{names[name]}  {name}")
        return lines


class OneLeg(NamedTuple):
    """The leg a check judges: the test `assembly` key, the `leg` its shards ran on, and the declared
    one-leg `families` (`one_leg_families.read`). A family declared for ANOTHER leg is expected to be dealt to no shard of
    this one; a family declared for this leg is checked as every other class."""
    assembly: str
    leg: str
    families: list[one_leg_families.Family]


def _partition_names(listed: Counter, stem: str) -> set[str]:
    """The listed display names of the classes that are `stem`'s partitions (`<stem><digits>.<method...>`)."""
    pattern = re.compile(re.escape(stem) + "[0-9]+[.]")
    return {n for n in listed if pattern.match(n)}


def check(label: str, listed: Counter, trx_paths: list[str], stopped_early: bool = False,
          carried: Counter | None = None, one_leg: OneLeg | None = None) -> Population:
    """Did the union of `trx_paths` execute exactly `listed`? Raises PopulationError when it cannot tell.
    `one_leg`: on this leg the families declared for the other one must NOT have run: their listed cases
    leave the expectation (they are not NEVER RAN), any of them in the trx is RAN ON THE WRONG LEG, and the verdict line
    counts them. A declared family that matches no listed class is a PopulationError (a rename or a stale stem would
    silently exempt, or never check, nothing), as is a leg the declaration does not know.
    `carried` (kb/Work PB5099): passes of EARLIER runs of the same tree (`passed_cases`, trx spelling) that this run did
    not repeat. A name this run executed is judged by this run alone (its result supersedes), and a carried name the
    listing never printed is dropped, so a carry can never make a case RAN TWICE or hide a NEVER RAN."""
    if not listed:
        raise PopulationError(f"{label}: the population is EMPTY — a check over nothing can never be clean")
    if not trx_paths and not carried:
        raise PopulationError(f"{label}: no trx file given")
    listed = spelled_as_trx(listed, label)   # ONE SPELLING: the trx logger's, on both sides
    exempt_names: set[str] = set()
    if one_leg is not None:
        if one_leg.leg not in one_leg_families.LEGS:
            raise PopulationError(f"{label}: the leg '{one_leg.leg}' is not one of {' or '.join(one_leg_families.LEGS)}")
        for family in (f for f in one_leg.families if f.assembly == one_leg.assembly):
            names = _partition_names(listed, family.stem)
            if not names:
                raise PopulationError(f"{label}: the one-leg family '{family.stem}' (declared for {family.leg}) matches "
                                      f"no listed class of {one_leg.assembly}: fix {one_leg_families.DECLARATION}")
            if family.leg != one_leg.leg:
                exempt_names |= names
    exempted = sum(listed[n] for n in exempt_names)
    listed = Counter({n: c for n, c in listed.items() if n not in exempt_names})
    if not listed:
        raise PopulationError(f"{label}: the population is EMPTY after the one-leg families' exemption")
    definitions, skipped = Counter(), Counter()
    for p in trx_paths:
        cases = read_trx(p)
        for n, c in cases.definitions.items():
            definitions[trx_spelling(n)] += c
        for n, c in cases.skipped.items():
            skipped[trx_spelling(n)] += c
    wrong_leg = Counter({n: c for n, c in definitions.items() if n in exempt_names})
    for n in wrong_leg:
        del definitions[n]
    kept = ((carried or Counter()) - definitions) & listed   # what this run did not repeat, of what was listed
    seen = definitions + kept
    over = definitions - listed
    ran_twice = Counter({n: c for n, c in over.items() if n in listed})
    not_listed = Counter({n: c for n, c in over.items() if n not in listed})
    skip_total = sum(skipped.values())
    return Population(label=label, discovered=sum(listed.values()),
                      ran=sum(seen.values()) - skip_total, skipped=skip_total, trx_files=len(trx_paths),
                      never_ran=listed - seen, ran_twice=ran_twice, not_listed=not_listed,
                      stopped_early=stopped_early, carried=sum(kept.values()), exempted=exempted,
                      exempt_leg=one_leg.leg if one_leg else "", wrong_leg=wrong_leg)


# ── the caller audit (DESIGN-test-build-ci.md §3.14.4 arm 6) ────────────────────────────────────────────────────────────────

#: `dotnet test` in COMMAND position: at the start of a line or string, or after a shell separator, `&`, `(`,
#: `$(` or a quote (not a backtick: in this tree that is Markdown prose far more often than a substitution). The
#: scrubbed form (`… test_population.py scrubbed dotnet test`) is never in command position, so it needs no
#: exemption of its own.
_COMMAND_POSITION = re.compile(r"(?:^|[;&|(\"']|\$\()\s*dotnet\s+test\b")
_ANY_DOTNET_TEST = re.compile(r"\bdotnet\s+test\b")
_SCRUBBED_RUN = re.compile(r"\bscrubbed\s+dotnet\s+test\b")
#: A name immediately followed by `=` or `:` — an assignment, an `env:` key, `-p:Name=`, `$env:Name =`.
_ASSIGNED = re.compile(r"([A-Za-z_][A-Za-z0-9_]*)\s*[:=]")
#: A run of the union check (`check` always reads `--trx`): what licenses a workflow to set SHARD.
_CHECKS_UNION = re.compile(r"\btest_population\.py\s+check\b")
#: A run of the after-host hand-off check (kb/Work PB5235): what licenses a workflow to set a generated target's variable.
_CHECKS_HANDED = re.compile(r"\bci_plan\.py\s+handed\b")


def handoff_variables(targets_file: Path | None = None) -> frozenset[str]:
    """The variable each generated target of the build graph is handed to its dependents' hosts in (kb/Work PB5231;
    scripts/build_targets.json, a `generated` target's `env`), upper-cased: a variable the scrub removes, which a workflow
    may set only where it checks after the hosts that they ran what they were handed (`ci_plan.py handed`). Read as data:
    buildgraph, the graph's reader, imports this module, and a script this one imports reaches every sparse checkout
    that runs it (scripts/sparse_checkout.py)."""
    data = json.loads((targets_file or REPO / "scripts" / "build_targets.json").read_text(encoding="utf-8"))
    return frozenset(str(t["env"]).upper() for t in data["targets"].values() if t.get("kind") == "generated")
MECHANISM = "scripts/test_population.py"
#: Documentation and data under scripts/ — prose that may QUOTE a command, never a runner.
_PROSE_SUFFIXES = frozenset({".md", ".txt", ".json", ".tsv", ".csv"})


def _code_lines(text: str) -> list[tuple[int, str]]:
    """Every line that is not a WHOLE-line `#` comment (bash, PowerShell, YAML)."""
    return [(i, line) for i, line in enumerate(text.split("\n"), 1) if not line.lstrip().startswith("#")]


def _python_findings(text: str, rel: str) -> tuple[bool, list[str]]:
    """A python file runs `dotnet test` through a `["dotnet", "test", …]` literal (must then call
    one of SCRUBBERS) or prints one as an instruction (must then print the scrubbed form). Docstrings are prose."""
    tree = ast.parse(text, filename=rel)
    docstrings = set()
    for node in ast.walk(tree):
        if isinstance(node, (ast.Module, ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)) and node.body:
            first = node.body[0]
            if isinstance(first, ast.Expr) and isinstance(first.value, ast.Constant):
                docstrings.add(id(first.value))
    subprocess_run, printed, scrubs, findings = False, False, False, []
    for node in ast.walk(tree):
        if isinstance(node, (ast.List, ast.Tuple)) and len(node.elts) >= 2 and all(
                isinstance(e, ast.Constant) for e in node.elts[:2]) and \
                [e.value for e in node.elts[:2]] == ["dotnet", "test"]:
            subprocess_run = True
        elif isinstance(node, ast.Call):
            f = node.func
            scrubs |= (isinstance(f, ast.Name) and f.id in SCRUBBERS) or (
                isinstance(f, ast.Attribute) and f.attr in SCRUBBERS)
        elif isinstance(node, ast.Constant) and isinstance(node.value, str) and id(node) not in docstrings:
            for line in node.value.splitlines():
                printed |= bool(_SCRUBBED_RUN.search(line))
                if _COMMAND_POSITION.search(line):
                    printed = True
                    findings.append(f"{rel}:{node.lineno}: prints an unscrubbed `dotnet test` instruction: "
                                    f"{line.strip()[:120]}")
    if subprocess_run and not scrubs:
        findings.append(f"{rel}: runs `dotnet test` without `env=scrubbed_env()`")
    return subprocess_run or printed, findings


def audit_callers(root: Path = REPO, handoffs: frozenset[str] | None = None) -> tuple[list[str], list[str]]:
    """(the sites that run `dotnet test`, the offenders). Scope: every script under `scripts/` except the command
    judges (COMMAND_JUDGES: they receive commands as data and run no test) and this mechanism; every workflow under `.github/workflows/`. A
    workflow may set SHARD where it checks the shards' union, and a generated target's hand-off variable (`handoffs`,
    by default `handoff_variables()`) where it checks the hand-off; every other scrubbed variable it sets narrows."""
    handoffs = handoff_variables() if handoffs is None else handoffs
    sites, offenders = [], []
    for path in sorted((root / "scripts").rglob("*")):
        rel = path.relative_to(root).as_posix()
        if not path.is_file() or "__pycache__" in rel or rel.startswith(COMMAND_JUDGES) or rel == MECHANISM \
                or path.suffix in _PROSE_SUFFIXES:
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        if path.suffix not in (".sh", ".ps1", ".py"):
            # FAIL CLOSED: a runner this audit cannot parse is named, never skipped as clean.
            if _ANY_DOTNET_TEST.search(text):
                sites.append(rel)
                offenders.append(f"{rel}: mentions `dotnet test` in a file type this audit cannot check "
                                 f"({path.suffix or 'no extension'}) — make it a .sh, .ps1 or .py script")
            continue
        if path.suffix == ".py":
            runs, findings = _python_findings(text, rel)
            if runs:
                sites.append(rel)
            offenders += findings
            continue
        code = _code_lines(text)
        if any(_ANY_DOTNET_TEST.search(line) for _, line in code):
            sites.append(rel)
        offenders += [f"{rel}:{i}: runs `dotnet test` unscrubbed: {line.strip()[:120]}"
                      for i, line in code if _COMMAND_POSITION.search(line)]
    wf_dir = root / ".github" / "workflows"
    for path in sorted([*wf_dir.glob("*.yml"), *wf_dir.glob("*.yaml")]) if wf_dir.is_dir() else []:
        rel = path.relative_to(root).as_posix()
        code = _code_lines(path.read_text(encoding="utf-8", errors="replace"))
        if any(_ANY_DOTNET_TEST.search(line) for _, line in code):
            sites.append(rel)
        # The shard variable divides a run only where the same workflow checks the shards' union (`ci-gate`).
        checks_union = any(_CHECKS_UNION.search(line) for _, line in code)
        # A generated target's variable hands a host the output its key names, only where the workflow checks after the
        # hosts that they ran it (kb/Work PB5235).
        checks_handed = any(_CHECKS_HANDED.search(line) for _, line in code)
        offenders += [f"{rel}:{i}: sets `{m.group(1)}`, a variable that narrows a `dotnet test` run"
                      + (", and runs no `test_population.py check` over its shards' trx" if m.group(1).upper() == SHARD else "")
                      + (", and runs no `ci_plan.py handed` check of the hand-off" if m.group(1).upper() in handoffs else "")
                      for i, line in code for m in _ASSIGNED.finditer(line)
                      if is_scrubbed(m.group(1)) and not (m.group(1).upper() == SHARD and checks_union)
                      and not (m.group(1).upper() in handoffs and checks_handed)]
    return sites, offenders


# ── THE FILTERED-RUN AUDIT: no filtered `dotnet test` treats exit 0 as evidence ──
#
# vstest answers a filter that matches nothing with a PASSING RUN OF ZERO TESTS, so every filter is a claim about which
# tests ran and needs its evidence. The hole was found four times in three shapes, each
# fixed at its own site; this scan over the FILE TREE, never a list, covers the next site the moment it is written. Two
# population assertions are admitted, recognised by SHAPE: a call of the guard (scripts/filter_population.py, which asks
# vstest per term whether it names a real test), or the SHARDED form (the shard lists its population through this file
# and uploads its trx, and the `ci-gate` job checks the shards' union against the listing, case by case; a stronger
# assertion, so a shard is not made to call the guard as well). Every check reads code, never a
# whole-line comment: a banner that talks about the guard is not a call of it.

#: The guard: a site satisfies the rule by naming it. It is exempt from its own rule (its docstring quotes the flag).
FILTER_GUARD = "filter_population.py"
#: vstest's filter flag, spelled in two halves so that this file, which runs `dotnet test` itself, is not a site of the
#: rule its own self-test plants.
_FILTER_FLAG = "--" + "filter"
#: The retried artifact actions (.github/actions/): the shards upload their trx, the checking job downloads them.
UPLOAD_ACTION, DOWNLOAD_ACTION = "./.github/actions/upload-results", "./.github/actions/download-results"
#: The filtered runs the scan must see on this tree, or it is broken (the gate does not filter: the
#: diagnostics regenerator and the verdict recorder are the filtered invocations left).
FILTER_SITES = ("scripts/gen-diagnostics-doc.ps1", "scripts/spec/record_verdicts.py")


def _filtered(code: str) -> bool:
    return "dotnet test" in code and _FILTER_FLAG in code


#: The commands that list a shard's population through `list_population`: this file's own `list`, and the merge group's
#: (`scripts/ci_plan.py list`, which hands a listing the generated outputs its target depends on; kb/Work PB5235).
SHARD_LISTERS = (f"{MECHANISM} list", "scripts/ci_plan.py list")


def _by_shard_union(code: str) -> bool:
    return any(lister in code for lister in SHARD_LISTERS) and TRX_LOGGER_MARK in code and UPLOAD_ACTION in code


def audit_filtered_runs(root: Path = REPO) -> tuple[list[str], list[str], list[str]]:
    """(the scripts that run a filtered `dotnet test`, the CI jobs that do, the offenders: each that asserts no
    population). Scope: every file under `scripts/` but the guard, the command judges (COMMAND_JUDGES: each receives
    a command as data and decides whether to allow it; forbidden_commands.py quotes filtered shapes to recognise them)
    and `__pycache__`; every
    job of every workflow under `.github/workflows/`. Only whole-line `#` comments are stripped: a trailing `#` cannot be
    told from one inside a string without parsing each language, and hiding real code is the failure this prevents."""
    from ci_workflow import jobs  # noqa: PLC0415 — this directory's: the one reader of a CI workflow's shape
    sites, job_sites, offenders = [], [], []
    for path in sorted((root / "scripts").rglob("*")):
        rel = path.relative_to(root).as_posix()
        if not path.is_file() or "__pycache__" in rel or rel.endswith(FILTER_GUARD) or rel.startswith(COMMAND_JUDGES):
            continue
        code = "\n".join(line for _, line in _code_lines(path.read_text(encoding="utf-8", errors="replace")))
        if _filtered(code):
            sites.append(rel)
            if FILTER_GUARD not in code:
                offenders.append(rel)
    wf_dir = root / ".github" / "workflows"
    for path in sorted(wf_dir.glob("*.yml")) if wf_dir.is_dir() else []:
        for j in jobs(path.read_text(encoding="utf-8")):
            if _filtered(j.code):
                job_sites.append(f"{path.name}:{j.id}")
                if FILTER_GUARD not in j.code and not _by_shard_union(j.code):
                    offenders.append(f"{path.name} job '{j.id}'")
    return sites, job_sites, offenders


def shard_union_checks(workflow: str) -> list[str]:
    """What is wrong with the shards' exemption in `workflow`: it holds only while a CI job checks the shards' union
    against the listing (`test_population.py check`, the downloaded trx), reading both halves, `--listing` and `--trx`,
    at the step that runs it (the job also counts its `needs`, which is not this check), never a count of either."""
    from ci_workflow import jobs  # noqa: PLC0415
    checking = [j for j in jobs(workflow) if f"{MECHANISM} check" in j.code and DOWNLOAD_ACTION in j.code]
    if not checking:
        return ["no CI job checks the test shards' union against the discovered population: the shard legs are "
                f"exempt from calling scripts/{FILTER_GUARD} only because that job asserts something stronger (kb/Work "
                "PB752, PB1718, PB4329); restore it, or make each shard leg call the guard"]
    code = "\n".join(s.code for s in checking[0].steps if f"{MECHANISM} check" in s.code)
    return ([f"the `{checking[0].id}` job's union check does not read {flag}" for flag in ("--listing", "--trx")
             if flag not in code]
            + ([f"the `{checking[0].id}` job's union check counts with `grep -c`"] if "grep -c" in code else [])
            + ([f"the `{checking[0].id}` job's union check names no --leg: a one-leg family (kb/Work PB6592) would be "
                "expected on both legs, or exempt on neither"] if "--leg" not in code else []))


# ── the self-test ─────────────────────────────────────────────────────────────────────────────────────────────


def synthetic_trx(path: Path, cases: list[tuple[str, list[str]]], stray_results: list[tuple[str, str, str]] = (),
                  messages: dict[str, str] | None = None) -> str:
    """A minimal trx: each case is (definition name, [result outcomes]), its test method's `className` the name up to
    its last `.` before any `(`; a stray result is (definition name it belongs to, the RESULT's own name, outcome) —
    the shape of a theory xunit could not serialize. `messages`: a failed case's error message, by name (what
    `failed_texts` reads)."""
    from xml.sax.saxutils import escape, quoteattr
    ids = {}
    defs, results = [], []
    for i, (name, outs) in enumerate(cases):
        tid = f"00000000-0000-0000-0000-{i:012d}"
        ids.setdefault(name, tid)
        cls = name.partition("(")[0].rpartition(".")[0]
        defs.append(f"<UnitTest name={quoteattr(name)} id=\"{tid}\"><TestMethod className={quoteattr(cls)} /></UnitTest>")
        msg = (messages or {}).get(name)
        body = f"<Output><ErrorInfo><Message>{escape(msg)}</Message></ErrorInfo></Output>" if msg is not None else ""
        results += [f"<UnitTestResult testId=\"{tid}\" testName={quoteattr(name)} outcome=\"{o}\">"
                    f"{body if o == 'Failed' else ''}</UnitTestResult>" for o in outs]
    for owner, result_name, outcome in stray_results:
        results.append(f"<UnitTestResult testId=\"{ids[owner]}\" testName={quoteattr(result_name)} "
                       f"outcome=\"{outcome}\" />")
    path.write_text("<?xml version=\"1.0\" encoding=\"utf-8\"?>\n"
                    "<TestRun xmlns=\"http://microsoft.com/schemas/VisualStudio/TeamTest/2010\">"
                    f"<Results>{''.join(results)}</Results><TestDefinitions>{''.join(defs)}</TestDefinitions>"
                    "</TestRun>\n", encoding="utf-8", newline="\n")
    return str(path)


def synthetic_listing(path: Path, names: list[str]) -> str:
    path.write_text("Test run for X.dll (.NETCoreApp,Version=v11.0)\n" + LISTED_MARK + "\n"
                    + "".join(f"    {n}\n" for n in names), encoding="utf-8", newline="\n")
    return str(path)


#: xunit.assert's own message for two collections that differ at their first element (a drift test comparing a list of
#: files with what the tree holds), as a failed case's trx holds it: the lines end CR LF, as xunit writes them on
#: Windows, and the marks above and below the values point at the first element.
COLLECTIONS_DIFFER = "\r\n".join((
    "Assert.Equal() Failure: Collections differ",
    " " * 43 + "↓ (pos 0)",
    'Expected: string[]                        ["IlDisassembler.cs", "MetadataNames.cs", "ObjectCodeMapReader.cs", '
    '"RepositoryIndex.cs", "RepositoryReader.cs"]',
    'Actual:   OrderedIterator<string, string> ["AssemblyPackager.cs", "IlDisassembler.cs", "MetadataNames.cs", '
    '"ObjectCodeMapReader.cs", "RepositoryIndex.cs", ···]',
    " " * 43 + "↑ (pos 0)"))


def self_test() -> int:
    from scratch_repo import remove_tree, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    results: list[tuple[str, bool, str]] = []

    def arm(name: str, ok: bool, detail: str = "") -> None:
        results.append((name, ok, detail))

    def rc_of(fn) -> tuple[int, str]:
        try:
            return (RC_EXACT, "") if fn() else (RC_RED, "")
        except PopulationError as e:
            return RC_ERROR, str(e)

    with tempfile.TemporaryDirectory() as tmp:
        d = Path(tmp)
        trunc = "N.T.Theory(text: \"aaaa\"···"
        population = ["N.A.One", "N.A.Two", "N.B.Three", trunc, trunc, "N.C.Skipped"]
        listing = synthetic_listing(d / "all.list.txt", population)
        listed = read_listings([listing])
        ok = lambda outs=("Passed",): list(outs)  # noqa: E731
        full = [(n, ok()) for n in population[:-1]] + [("N.C.Skipped", ["NotExecuted"])]

        p = check("exact", listed, [synthetic_trx(d / "exact.trx", full)])
        arm("exact population, a truncated name listed twice, one skip", p.exact and p.discovered == 6
            and p.ran == 5 and p.skipped == 1 and "EXACT — 5/6 cases ran (skipped 1)" in p.verdict_line(),
            p.verdict_line())

        p = check("short", listed, [synthetic_trx(d / "short.trx", [c for c in full if c[0] != "N.A.Two"])])
        arm("short: a dropped case is NEVER RAN, named", not p.exact and p.never_ran == Counter({"N.A.Two": 1})
            and any("NEVER RAN" in ln and "N.A.Two" in ln for ln in p.report()[1:]), p.verdict_line())

        p = check("truncated", listed, [synthetic_trx(d / "trunc.trx", [c for c in full if c[0] != trunc] + [(trunc, ok())])])
        arm("short by multiplicity: one of two rows sharing a truncated name dropped",
            p.never_ran == Counter({trunc: 1}), p.verdict_line())

        p = check("over", listed, [synthetic_trx(d / "over.trx", full + [("N.B.Three", ok())])])
        arm("over: a case twice is RAN TWICE, named", p.ran_twice == Counter({"N.B.Three": 1}) and not p.never_ran
            and "1 RAN TWICE" in p.verdict_line(), p.verdict_line())

        shard1 = synthetic_trx(d / "shard1.trx", [c for c in full if c[0] in ("N.A.One", "N.A.Two", trunc)])
        shard2 = synthetic_trx(d / "shard2.trx", [c for c in full if c[0] in ("N.A.Two", "N.C.Skipped")])
        executed = sum(read_trx(shard1).definitions.values()) + sum(read_trx(shard2).definitions.values())
        p = check("overlap", listed, [shard1, shard2])
        arm("shard overlap that KEEPS THE COUNT (a count guard passes it; this is red)",
            executed == sum(listed.values()) and p.ran_twice == Counter({"N.A.Two": 1})
            and p.never_ran == Counter({"N.B.Three": 1}), f"counted {executed}; {p.verdict_line()}")

        # ONE-LEG FAMILIES: the three outcomes of a family declared for one leg, and the loud refusals.
        fam_stem = "N.Fam_P"
        fam_cases = ["N.Fam_P0.Agrees(p: 1)", "N.Fam_P1.Agrees(p: 2)"]
        fam_listed = read_listings([synthetic_listing(d / "fam.list.txt", ["N.A.One", "N.A.Two", *fam_cases])])
        fam_declared = [one_leg_families.Family("Conformance", fam_stem, "Linux")]
        others = [(n, ok()) for n in ("N.A.One", "N.A.Two")]
        on_linux = OneLeg("Conformance", "Linux", fam_declared)
        on_windows = OneLeg("Conformance", "Windows", fam_declared)

        p = check("right-linux", fam_listed, [synthetic_trx(d / "fl.trx", others + [(n, ok()) for n in fam_cases])],
                  one_leg=on_linux)
        arm("one-leg right (declared leg): the family ran, checked as every class, nothing exempt", p.exact
            and p.ran == 4 and p.exempted == 0 and "exempt" not in p.verdict_line(), p.verdict_line())
        p = check("right-windows", fam_listed, [synthetic_trx(d / "fw.trx", others)], one_leg=on_windows)
        arm("one-leg right (other leg): the family ran nowhere, is not NEVER RAN, and the line counts the 2 exempt",
            p.exact and p.ran == 2 and p.discovered == 2 and p.exempted == 2
            and "2 cases exempt on the Windows leg" in p.verdict_line(), p.verdict_line())
        p = check("wrong-leg", fam_listed, [synthetic_trx(d / "ww.trx", others + [(fam_cases[0], ok())])], one_leg=on_windows)
        arm("one-leg ran on the wrong leg: RAN ON THE WRONG LEG, named, red, and not RAN TWICE or NOT IN THE POPULATION",
            not p.exact and p.defective and p.wrong_leg == Counter({fam_cases[0]: 1}) and not p.ran_twice
            and not p.not_listed and "1 RAN ON THE WRONG LEG (Windows)" in p.verdict_line()
            and any("RAN ON THE WRONG LEG" in ln and fam_cases[0] in ln for ln in p.report()[1:]), p.verdict_line())
        p = check("never-ran", fam_listed, [synthetic_trx(d / "nl.trx", others + [(fam_cases[0], ok())])], one_leg=on_linux)
        arm("one-leg never ran on its leg: the dropped partition is NEVER RAN, named",
            not p.exact and p.never_ran == Counter({fam_cases[1]: 1}) and not p.wrong_leg, p.verdict_line())
        p = check("no-leg", fam_listed, [synthetic_trx(d / "nf.trx", others)])
        arm("no leg named (the local gate, battery): nothing is exempt, a family that did not run is NEVER RAN",
            p.never_ran == Counter({n: 1 for n in fam_cases}) and p.exempted == 0, p.verdict_line())
        rc, why = rc_of(lambda: check("stale", fam_listed, [synthetic_trx(d / "st.trx", others)], one_leg=OneLeg(
            "Conformance", "Windows", [one_leg_families.Family("Conformance", "N.Renamed_P", "Linux")])).exact)
        arm("a declared family that matches no listed class is an ERROR, never a silent no-op", rc == RC_ERROR
            and "matches no listed class" in why, why)
        arm("a family of another assembly is not this check's: its stem need not be listed", check(
            "other", fam_listed, [synthetic_trx(d / "oa.trx", others + [(n, ok()) for n in fam_cases])],
            one_leg=OneLeg("Unit", "Windows", fam_declared)).exact)
        rc, why = rc_of(lambda: check("badleg", fam_listed, [synthetic_trx(d / "bl.trx", others)],
                                      one_leg=OneLeg("Conformance", "macOS", fam_declared)).exact)
        arm("a leg the declaration does not know is an ERROR", rc == RC_ERROR and "macOS" in why, why)
        rc, why = rc_of(lambda: check("allexempt", read_listings([synthetic_listing(d / "ae.list.txt", fam_cases)]),
                                      [synthetic_trx(d / "ae.trx", [])], one_leg=on_windows).exact)
        arm("a population left empty by the exemption is an ERROR, never clean", rc == RC_ERROR and "EMPTY" in why, why)

        methods = read_listings([synthetic_listing(d / "methods.list.txt",
                                                   ["N.G_P0.Golden(p: 1)", "N.G_P1.Golden(p: 2)", "N.G_P1.Golden",
                                                    "N.G_P1.NotGolden(p: \"x.Golden(\")", "N.H.Golden_Other"])])
        golden = of_method(methods, "Golden")
        arm("--method keeps exactly the listed cases of that method, partition classes included (kb/Work PB4329: "
            "INV-1-strong's filtered shards)", sorted(golden) == ["N.G_P0.Golden(p: 1)", "N.G_P1.Golden",
                                                                 "N.G_P1.Golden(p: 2)"], str(sorted(golden)))
        rc, why = rc_of(lambda: check("none", of_method(methods, "Absent"), [synthetic_trx(d / "m.trx", [])]).exact)
        arm("--method naming no listed method is an EMPTY population: an ERROR, never clean", rc == RC_ERROR
            and "EMPTY" in why, why)

        p = check("skip", listed, [synthetic_trx(d / "skip.trx", full)])
        arm("skipped: a NotExecuted-only definition is counted skipped, never ran", p.skipped == 1 and p.ran == 5)

        stray = [("N.A.One", "N.A.One(row: 1)", "Passed"), ("N.A.One", "N.A.One(row: 2)", "Passed")]
        p = check("defs", listed, [synthetic_trx(d / "defs.trx", full, stray)])
        arm("definitions, not result names: an unserializable theory's per-row results are not cases",
            p.exact, p.verdict_line())

        # THE RETRY OF A MEASURED TREE (kb/Work PB5099): passes carried from an earlier run, the rest run again.
        first_run = synthetic_trx(d / "first-run.trx", [(n, ok()) for n in population[:3]]
                                  + [(population[3], ["Failed"]), (population[4], ok()), ("N.C.Skipped", ["NotExecuted"])])
        carried = passed_cases([first_run])
        again = not_passed(listed, carried)
        arm("passed_cases keeps a definition with a Passed result and no Failed one: a failed row, a skip and a "
            "non-observation are not passes, and the retry names exactly the cases left, once each",
            carried == Counter(population[:3] + [population[4]]) and again == {trunc: 1, "N.C.Skipped": 1}, str(again))
        retry = synthetic_trx(d / "retry.trx", [(trunc, ok()), (trunc, ok()), ("N.C.Skipped", ["NotExecuted"])])
        p = check("retry", listed, [retry], carried=carried)
        arm("a retry composes with the passes it carried: EXACT, the carried count named on the line, the skip still "
            "counted skipped", p.exact and p.ran == 5 and p.carried == 3 and p.skipped == 1
            and "3 carried from earlier runs of this tree" in p.verdict_line(), p.verdict_line())
        p = check("retry-short", listed, [synthetic_trx(d / "retry-short.trx", [("N.C.Skipped", ["NotExecuted"])])],
                  carried=carried)
        arm("a case neither carried nor run again is still NEVER RAN, and a retry that repeats a carried case "
            "supersedes it instead of running it twice",
            p.never_ran == Counter({trunc: 1}) and not p.ran_twice
            and check("repeat", listed, [synthetic_trx(d / "repeat.trx", full)], carried=carried).exact,
            p.verdict_line())
        p = check("all-carried", listed, [], carried=carried + Counter({"N.C.Skipped": 1, "N.Not.Listed": 3}))
        rc, why = rc_of(lambda: check("none", listed, []).exact)
        arm("a carry the listing never printed is dropped, never a NOT IN THE POPULATION; no trx and no carry is still "
            "an ERROR", not p.not_listed and p.carried == 5 and rc == RC_ERROR and "no trx file" in why,
            f"{p.verdict_line()} {why}")

        p = check("foreign", listed, [synthetic_trx(d / "foreign.trx", full + [("Other.Assembly.Test", ok())])])
        arm("a definition the listing never printed is NOT IN THE POPULATION", not p.exact
            and p.not_listed == Counter({"Other.Assembly.Test": 1}), p.verdict_line())

        p = check("early", listed, [synthetic_trx(d / "early.trx", full[:2])], stopped_early=True)
        arm("stopped early: the remainder is NOT RUN and the verdict RED/INCOMPLETE", not p.exact
            and "RED/INCOMPLETE" in p.verdict_line() and "NOT RUN" in p.verdict_line() and not p.defective,
            p.verdict_line())
        p = check("early-foreign", listed, [synthetic_trx(d / "early-foreign.trx", full[:2] + [("Other.T", ok())])],
                  stopped_early=True)
        arm("stopped early, a name the listing never printed is still a DEFECT (kb/Work PB4274: a leg-1-only gate "
            "printed it and stayed GREEN)", p.defective and p.not_listed == Counter({"Other.T": 1}), p.verdict_line())

        # ONE SPELLING: the listing prints xunit's display name, the trx logger rewrites every UTF-16
        # code unit outside XML's range as a backslash-u escape. Each trx name below is spelled as that logger writes it.
        clef, adlam = "\U0001D15E", "\U0001E900"
        uni = [f'N.U.T(text: "{clef}")', f'N.U.T(text: "a{adlam} ")', 'N.U.T(text: "x\\xdc00y")',
               f'N.U.T(text: "z{chr(0xFFFF)}")', 'N.U.T(text: "\\\\ud834\\\\udd5e")']
        as_trx = ['N.U.T(text: "\\ud834\\udd5e")', 'N.U.T(text: "a\\ud83a\\udd00 ")', 'N.U.T(text: "x\\xdc00y")',
                  'N.U.T(text: "z\\uffff")', 'N.U.T(text: "\\\\ud834\\\\udd5e")']
        uni_listed = read_listings([synthetic_listing(d / "uni.list.txt", uni)])
        arm("trx_spelling is the trx logger's rewrite: a supplementary character is its two surrogates, U+FFFF is "
            "escaped, a lone surrogate xunit already wrote as \\xdc00 and a doubled backslash are untouched, and it is "
            "the identity on its own output", [trx_spelling(n) for n in uni] == as_trx
            and [trx_spelling(n) for n in as_trx] == as_trx, str([ascii(trx_spelling(n)) for n in uni]))
        p = check("uni", uni_listed, [synthetic_trx(d / "uni.trx", [(n, ok()) for n in as_trx])])
        arm("a supplementary pair, a lone surrogate, U+FFFF and the literal escape text each meet their own trx name: "
            "EXACT", p.exact and p.discovered == 5, "\n        ".join(p.report()))
        p = check("uni-short", uni_listed, [synthetic_trx(d / "uni-short.trx", [(n, ok()) for n in as_trx[1:]])])
        arm("the literal text \\\\ud834\\\\udd5e that ran does not stand in for the character that did not: NEVER RAN, "
            "named in the trx spelling", p.never_ran == Counter({as_trx[0]: 1}) and not p.not_listed,
            "\n        ".join(p.report()))
        clash = synthetic_listing(d / "clash.list.txt", [f'N.U.T(text: "{clef}")', 'N.U.T(text: "\\ud834\\udd5e")'])
        rc, why = rc_of(lambda: check("clash", read_listings([clash]), [synthetic_trx(d / "clash.trx", [])]).exact)
        arm("two listed names the logger writes alike (the character, and that text unescaped by a display name) are "
            "an ERROR naming both, never one merged count", rc == RC_ERROR and "two listed names" in why, why)

        other = synthetic_listing(d / "other.list.txt", population[:-1])
        rc, why = rc_of(lambda: read_listings([listing, other]))
        arm("two listings that disagree are an ERROR", rc == RC_ERROR and "LISTINGS DISAGREE" in why, why)
        rc, why = rc_of(lambda: check("gone", listed, [str(d / "absent.trx")]).exact)
        arm("a missing trx is an ERROR, never a finding", rc == RC_ERROR, why)
        (d / "bad.trx").write_text("<not-a-trx/>", encoding="utf-8", newline="\n")
        rc, why = rc_of(lambda: check("bad", listed, [str(d / "bad.trx")]).exact)
        arm("a file that is not a trx is an ERROR", rc == RC_ERROR, why)
        (d / "torn.trx").write_text("<TestRun><Results><UnitTestResult outcome=\"" + chr(1) + "\"/>", encoding="utf-8",
                                    newline="\n")
        try:
            trx_root(d / "torn.trx")
            torn = None
        except UnreadableTrx as e:
            torn = e
        arm("a torn trx is an UnreadableTrx that names the file and carries its path (kb/Work PB3661), the one reader "
            "every trx consumer shares", torn is not None and torn.path == d / "torn.trx" and str(d / "torn.trx") in str(torn),
            str(torn))
        (d / "nomark.txt").write_text("No test is available in X.dll\n", encoding="utf-8", newline="\n")
        rc, why = rc_of(lambda: read_listings([str(d / "nomark.txt")]))
        arm("a listing without the vstest marker is an ERROR", rc == RC_ERROR, why)
        rc, why = rc_of(lambda: check("empty", read_listings([synthetic_listing(d / "e.txt", [])]),
                                      [synthetic_trx(d / "e.trx", [])]).exact)
        arm("an EMPTY population is an ERROR, never clean", rc == RC_ERROR and "EMPTY" in why, why)
        body = parse_listing(LISTED_MARK + "\n    A.B\n     \n  not a case\n    C.D  \n", "inline")
        arm("the listing parser keeps 4-space-indented names verbatim", body == Counter({"A.B": 1, "C.D  ": 1}),
            str(body))
        odd = 'N.T.M(text: "a b\u0085c\x0cd")'
        crlf = parse_listing(f"{LISTED_MARK}\r\n    {odd}\r\n    N.T.Plain\r\n", "crlf")
        rc, why = rc_of(lambda: parse_listing(f"{LISTED_MARK}\n    N.T.M(text: \"a\rb\")\n", "cr"))
        arm("ONE LINE RULE with the retry file (kb/Work PB5872 follow-up B): a listed name holding U+2028, U+0085 or a "
            "form feed stays ONE name, as .NET's ReadAllLines reads its retry-file line, and a CRLF listing loses only its "
            "line ends; a name holding a carriage return, which no retry line can carry, is refused, named",
            crlf == Counter({odd: 1, "N.T.Plain": 1}) and rc == RC_ERROR and "carriage return" in why,
            f"{crlf} {why}")

        scrubbed = ["WISEOWL_COBOL_GATE_FIRST", "wiseowl_cobol_gate_first", "WISEOWL_COBOL_GATE_ANYTHING", "VSTestTestCaseFilter",
                    "VSTestSetting", "vstest_host_debug", "RunSettingsFilePath"]
        kept = ["WISEOWL_COBOL_COMPILE_CACHE", "PATH", "RUNSETTINGS", "WISEOWL_COBOL_GATE"]
        scrubbed.append("wiseowl_cobol_shard")
        kept.append("WISEOWL_COBOL_SHARDS")
        arm("the scrub rule names the gate's channel (WISEOWL_COBOL_GATE_*), VSTest*, RunSettingsFilePath and CI's shard "
            "variable (any case), nothing else", all(map(is_scrubbed, scrubbed)) and not any(map(is_scrubbed, kept))
            and is_scrubbed(SHARD))
        planted = {**os.environ, "WISEOWL_COBOL_GATE_LEG": "1", "VSTestTestCaseFilter": "X~Y", "W71D_KEEP": "kept"}
        probe = subprocess.run([sys.executable, __file__, "scrubbed", sys.executable, "-c",
                                "import os; print(sorted(k for k in os.environ if k.upper() in "
                                "('WISEOWL_COBOL_GATE_LEG', 'VSTESTTESTCASEFILTER', 'W71D_KEEP')))"],
                               env=planted, capture_output=True, text=True)
        arm("`scrubbed <command>` runs the command without a planted gate variable or VSTest variable",
            probe.returncode == 0 and probe.stdout.strip() == "['W71D_KEEP']", probe.stdout + probe.stderr)

        r = d / "repo"
        files = {
            "scripts/bad.sh": "dotnet test tests/X --no-build\n",
            "scripts/good.sh": "\"$PY\" scripts/test_population.py scrubbed dotnet test tests/X --no-build\n"
                               "# dotnet test in a comment is not a run\n",
            "scripts/bad.ps1": "& dotnet test @testArgs *> $log\n",
            "scripts/good.ps1": "& python scripts/test_population.py scrubbed dotnet test @testArgs *> $log\n",
            "scripts/bad.py": "import subprocess\nsubprocess.run([\"dotnet\", \"test\", \"x\"])\n",
            "scripts/good.py": "from test_population import scrubbed_env\nimport subprocess\n"
                               "subprocess.run([\"dotnet\", \"test\", \"x\"], env=scrubbed_env())\n",
            "scripts/prose.py": "\"\"\"Runs one `dotnet test` leg.\n\ndotnet test tests/X\n\"\"\"\n"
                                "HELP = 'the leg\\'s complete `dotnet test` output'\n",
            "scripts/instruction.py": "GATE = f'    dotnet test {1} --no-build'\n",
            "scripts/good_instruction.py": "GATE = f'    python scripts/test_population.py scrubbed dotnet test {1}'\n",
            "scripts/hooks/hook.sh": "dotnet test tests/X\n",
            "scripts/pipeline/run_rule.py": "REFUSED = [('dotnet', 'test', 'x')]\nSAY = 'dotnet test x'\n",
            "scripts/selftests/pipeline/run_rule/test_rule.py": "CASES = [('dotnet', 'test', 'x')]\n",
            "scripts/host.py": "import subprocess\nimport test_population\n"
                               "subprocess.run([\"dotnet\", \"test\", \"x\"], env=test_population.test_host_env())\n",
            "scripts/runner.cmd": "dotnet test tests/X\n",
            "scripts/NOTES.md": "run dotnet test tests/X by hand\n",
            ".github/workflows/bad.yml": "jobs:\n  a:\n    env:\n      VSTestTestCaseFilter: x\n    steps:\n"
                                        "      - run: dotnet test tests/X\n"
                                        "      - run: echo \"WISEOWL_COBOL_GATE_LEG=1\" >> $GITHUB_ENV\n",
            ".github/workflows/good.yml": "jobs:\n  a:\n    env:\n      WISEOWL_COBOL_NIST_STD: '2023'\n    steps:\n"
                                         "      - run: dotnet test tests/X\n",
            # CI's shards: set where the workflow checks their union, a narrowing everywhere else.
            ".github/workflows/sharded.yml": "jobs:\n  a:\n    env:\n      WISEOWL_COBOL_SHARD: 1/2\n    steps:\n"
                                            "      - run: dotnet test tests/X\n  gate:\n    steps:\n"
                                            "      - run: python scripts/test_population.py check --label X \\\n"
                                            "          --listing l.txt --trx s-*/X.trx\n",
            ".github/workflows/unchecked.yml": "jobs:\n  a:\n    env:\n      WISEOWL_COBOL_SHARD: 1/2\n    steps:\n"
                                              "      - run: dotnet test tests/X\n"
                                              "      # python scripts/test_population.py check in a comment checks nothing\n",
            # a generated target's hand-off (kb/Work PB5235): set where the workflow checks it, a narrowing elsewhere
            ".github/workflows/handed.yml": "jobs:\n  a:\n    steps:\n      - env:\n          WISEOWL_COBOL_GATE_SUITE: s\n"
                                            "        run: dotnet test tests/X\n"
                                            "      - run: python scripts/ci_plan.py handed --targets x\n",
            ".github/workflows/unhanded.yml": "jobs:\n  a:\n    steps:\n      - env:\n          WISEOWL_COBOL_GATE_SUITE: s\n"
                                              "        run: dotnet test tests/X\n"
                                              "      # python scripts/ci_plan.py handed in a comment checks nothing\n",
        }
        for rel, text in files.items():
            (r / rel).parent.mkdir(parents=True, exist_ok=True)
            (r / rel).write_text(text, encoding="utf-8", newline="\n")
        sites, offenders = audit_callers(r)
        flagged = {o.split(":", 1)[0] for o in offenders}
        want = {"scripts/bad.sh", "scripts/bad.ps1", "scripts/bad.py", "scripts/instruction.py",
                "scripts/runner.cmd", ".github/workflows/bad.yml", ".github/workflows/unchecked.yml",
                ".github/workflows/unhanded.yml"}
        arm("audit-callers flags every unscrubbed shape and passes every scrubbed one (an unparsable runner type "
            "fails closed, a Markdown note is prose; a generated target's hand-off variable is set only beside "
            "`ci_plan.py handed`)", flagged == want and "WISEOWL_COBOL_GATE_SUITE" in handoff_variables(),
            f"flagged {sorted(flagged)}")
        arm("audit-callers: a docstring or a help string is prose, a command judge (a hook, the run rule and its "
            "cases) is out of scope, a comment is not a run, and each scrubber of SCRUBBERS scrubs",
            "scripts/prose.py" not in sites and "scripts/hooks/hook.sh" not in sites and "scripts/good.sh" in sites
            and not any(s.startswith(("scripts/pipeline/", "scripts/selftests/")) for s in sites)
            and "scripts/host.py" in sites
            and "scripts/good_instruction.py" in sites and "scripts/good.py" in sites
            and sum(1 for o in offenders if o.startswith(".github/workflows/bad.yml")) == 2, f"sites {sites}")
        remove_tree(r)

        # THE RED CLASSES: the classes of the definitions with a Failed result, read through trx_root.
        reds = d / "reds"
        reds.mkdir()
        red_files = [synthetic_trx(reds / "a.trx", [("N.A.One", ["Passed"]), ("N.A.Two", ["Failed"]),
                                                    ("N.B.T(x: \"a.b\")", ["Failed"])]),
                     synthetic_trx(reds / "b.trx", [("N.C.One", ["NotExecuted"]), ("N.D.One", ["Passed", "Failed"])])]
        arm("red_classes: the class of every definition with a Failed result, across files; none for a pass or a skip",
            red_classes(red_files) == {"N.A", "N.B", "N.D"} and red_classes([]) == set(), str(red_classes(red_files)))
        (reds / "torn.trx").write_text("<TestRun", encoding="utf-8", newline="\n")
        rc, why = rc_of(lambda: red_classes([reds / "torn.trx"]))
        arm("red_classes: an unreadable trx raises UnreadableTrx naming the file", rc == RC_ERROR and "torn.trx" in why, why)
        arm("red_cases: the name of every definition with a Failed result, across files (the landing lane's "
            "classification compares them with a gate record, kb/Work PB4271); none for a pass or a skip",
            red_cases(red_files) == {"N.A.Two", "N.B.T(x: \"a.b\")", "N.D.One"} and red_cases([]) == set(),
            str(red_cases(red_files)))
        arm("the XML range is stated once, as escapes: the kept and the rewritten characters are its two sides",
            all(ord(ch) < 0x80 for ch in XML_RANGE) and _IS_XML.match("\ud7ff") and _IS_XML.match("\ue000")
            and _IS_XML.match("\ufffd") and not _IS_XML.match("\uffff") and _NOT_XML.search("\uffff")
            and _NOT_XML.search("\U0001d15e") and not _NOT_XML.search("\t\n\r ~"), XML_RANGE)

    # THE CAUSE A MESSAGE NAMES (`failure_cause`): the messages are xunit.assert 2.9.2's own for a failed assertion, one
    # arm for each shape of what it compared. A mark (`↓ (pos 3)`) is a line of its own; an indent is xunit's alignment.
    def says(*lines: str) -> str | None:
        return failure_cause("\n".join(lines))

    got = failure_cause(COLLECTIONS_DIFFER)
    arm("failure_cause: two collections that differ at their first element, a list of files and what the tree holds: the "
        "header, the expected and the actual in one line, each whole with its padding collapsed, so the element the "
        "actual holds that the expected does not is on the line",
        got == ("Assert.Equal() Failure: Collections differ | Expected: string[] [\"IlDisassembler.cs\", "
                "\"MetadataNames.cs\", \"ObjectCodeMapReader.cs\", \"RepositoryIndex.cs\", \"RepositoryReader.cs\"] | "
                "Actual: OrderedIterator<string, string> [\"AssemblyPackager.cs\", \"IlDisassembler.cs\", "
                "\"MetadataNames.cs\", \"ObjectCodeMapReader.cs\", \"RepositoryIndex.cs\", ···]"), repr(got))
    shapes = (
        ("two values", (
            "Assert.Equal() Failure: Values differ", "Expected: 1", "Actual:   2"),
         "Assert.Equal() Failure: Values differ | Expected: 1 | Actual: 2"),
        ("two strings, a mark above them and one below", (
            "Assert.Equal() Failure: Strings differ", "              ↓ (pos 3)", 'Expected: "abcdef"',
            'Actual:   "abcxyz"', "              ↑ (pos 3)"),
         'Assert.Equal() Failure: Strings differ | Expected: "abcdef" | Actual: "abcxyz"'),
        ("two strings, the mark below them alone (the shorter ends where the other goes on)", (
            "Assert.Equal() Failure: Strings differ", 'Expected: "abc"', 'Actual:   "abcd"', "              ↑ (pos 3)"),
         'Assert.Equal() Failure: Strings differ | Expected: "abc" | Actual: "abcd"'),
        ("two strings that differ in a run of spaces, which is the string's own and stays", (
            "Assert.Equal() Failure: Strings differ", "             ↓ (pos 2)", 'Expected: "a  b"', 'Actual:   "a b"',
            "             ↑ (pos 2)"),
         'Assert.Equal() Failure: Strings differ | Expected: "a  b" | Actual: "a b"'),
        ("two strings with runs of spaces and escapes of their own, the run beside the difference left whole", (
            "Assert.Equal() Failure: Strings differ", "                               ↓ (pos 20)",
            'Expected: "INE < THAN SPACE    PASS  SEQ-TEST-GF-6\\n "',
            'Actual:   "INE < THAN SPACE    FAIL* SEQ-TEST-GF-6\\n\\n"', "                               ↑ (pos 20)"),
         'Assert.Equal() Failure: Strings differ | Expected: "INE < THAN SPACE    PASS  SEQ-TEST-GF-6\\n " | '
         'Actual: "INE < THAN SPACE    FAIL* SEQ-TEST-GF-6\\n\\n"'),
        ("two collections, the window xunit cuts around the first difference", (
            "Assert.Equal() Failure: Collections differ", "                        ↓ (pos 17)",
            "Expected: [···, 16, 17, 18, 19, 20, ···]", "Actual:   [···, 16, 17, 999, 19, 20, ···]",
            "                        ↑ (pos 17)"),
         "Assert.Equal() Failure: Collections differ | Expected: [···, 16, 17, 18, 19, 20, ···] | "
         "Actual: [···, 16, 17, 999, 19, 20, ···]"),
        ("an item not found in a collection", (
            "Assert.Contains() Failure: Item not found in collection", "Collection: [1, 2, 3]", "Not found:  4"),
         "Assert.Contains() Failure: Item not found in collection | Collection: [1, 2, 3] | Not found: 4"),
        ("a sub-string not found", (
            "Assert.Contains() Failure: Sub-string not found", 'String:    "Hello World"', 'Not found: "foo"'),
         'Assert.Contains() Failure: Sub-string not found | String: "Hello World" | Not found: "foo"'),
        ("an item that was found, the mark between the header and the lines", (
            "Assert.DoesNotContain() Failure: Item found in collection", "                ↓ (pos 1)",
            "Collection: [1, 2, 3]", "Found:      2"),
         "Assert.DoesNotContain() Failure: Item found in collection | Collection: [1, 2, 3] | Found: 2"),
        ("a collection that held more than one item", (
            "Assert.Single() Failure: The collection contained 2 items", "Collection: [1, 2]"),
         "Assert.Single() Failure: The collection contained 2 items | Collection: [1, 2]"),
        ("a collection that was not empty", (
            "Assert.Empty() Failure: Collection was not empty", "Collection: [1, 2, 3]"),
         "Assert.Empty() Failure: Collection was not empty | Collection: [1, 2, 3]"),
        ("a value outside its range", (
            "Assert.InRange() Failure: Value not in range", "Range:  (1 - 3)", "Actual: 9"),
         "Assert.InRange() Failure: Value not in range | Range: (1 - 3) | Actual: 9"),
        ("a count that differs, a label of two words", (
            "Assert.Collection() Failure: Mismatched item count", "Collection:     [1, 2, 3]", "Expected count: 1",
            "Actual count:   3"),
         "Assert.Collection() Failure: Mismatched item count | Collection: [1, 2, 3] | Expected count: 1 | "
         "Actual count: 3"),
        ("an exception that was not thrown, the expected alone", (
            "Assert.Throws() Failure: No exception was thrown",
            "Expected: typeof(System.InvalidOperationException)"),
         "Assert.Throws() Failure: No exception was thrown | Expected: typeof(System.InvalidOperationException)"),
        ("an inspector that failed, its own assertion nested: the run ends at the stack trace", (
            "Assert.Collection() Failure: Item comparison failure", "                ↓ (pos 1)", "Collection: [1, 2]",
            "Error:      Assert.Equal() Failure: Values differ", "            Expected: 5", "            Actual:   2",
            "            Stack Trace:", "               at N.Case.Inspect(Int32 x)"),
         "Assert.Collection() Failure: Item comparison failure | Collection: [1, 2] | "
         "Error: Assert.Equal() Failure: Values differ | Expected: 5 | Actual: 2"),
        ("the items an Assert.All lists, the first alone: its index, its item and its error, the assertion nested under "
         "the error read as any other", (
            "Assert.All() Failure: 2 out of 3 items in the collection did not pass.", "[1]: Item:  2",
            "     Error: Assert.Equal() Failure: Values differ", "            Expected: 1", "            Actual:   2",
            "[2]: Item:  3", "     Error: Assert.Equal() Failure: Values differ", "            Expected: 1",
            "            Actual:   3"),
         "Assert.All() Failure: 2 out of 3 items in the collection did not pass. | [1]: Item: 2 | "
         "Error: Assert.Equal() Failure: Values differ | Expected: 1 | Actual: 2"),
        ("an Assert.All whose item failed with a message of the test's own", (
            "Assert.All() Failure: 1 out of 2 items in the collection did not pass.", '[1]: Item:  "b.cs"',
            "     Error: b.cs must start with a"),
         'Assert.All() Failure: 1 out of 2 items in the collection did not pass. | [1]: Item: "b.cs" | '
         "Error: b.cs must start with a"),
        ("an Assert.All whose item failed on two strings, the marks inside its error left out", (
            "Assert.All() Failure: 1 out of 2 items in the collection did not pass.", '[1]: Item:  "abd"',
            "     Error: Assert.Equal() Failure: Strings differ", "                         ↓ (pos 2)",
            '            Expected: "abc"', '            Actual:   "abd"', "                         ↑ (pos 2)"),
         'Assert.All() Failure: 1 out of 2 items in the collection did not pass. | [1]: Item: "abd" | '
         'Error: Assert.Equal() Failure: Strings differ | Expected: "abc" | Actual: "abd"'),
        ("an Assert.All whose item is a collection: a `[` after the label is the item's value, not another index", (
            "Assert.All() Failure: 1 out of 1 items in the collection did not pass.", "[0]: Item:  [1, 2]",
            "     Error: Assert.Single() Failure: The collection contained 2 items", "            Collection: [1, 2]"),
         "Assert.All() Failure: 1 out of 1 items in the collection did not pass. | [0]: Item: [1, 2] | "
         "Error: Assert.Single() Failure: The collection contained 2 items | Collection: [1, 2]"),
        ("an Assert.All whose indexes xunit pads to one width: the first item's lines alone", (
            "Assert.All() Failure: 3 out of 12 items in the collection did not pass.", "[9]:  Item:  9",
            "      Error: item 9 is too big", "[10]: Item:  10", "      Error: item 10 is too big", "[11]: Item:  11",
            "      Error: item 11 is too big"),
         "Assert.All() Failure: 3 out of 12 items in the collection did not pass. | [9]: Item: 9 | "
         "Error: item 9 is too big"),
        ("an Assert.All whose item failed with a message of several lines: its first line, xunit not indenting the rest", (
            "Assert.All() Failure: 1 out of 2 items in the collection did not pass.", '[1]: Item:  "b"',
            "     Error: line one", "line two", "line three"),
         'Assert.All() Failure: 1 out of 2 items in the collection did not pass. | [1]: Item: "b" | Error: line one'),
        ("an Assert.All inside an Assert.All: the inner items are items too, so the run ends at the first of them", (
            "Assert.All() Failure: 2 out of 2 items in the collection did not pass.", "[0]: Item:  [1, 2]",
            "     Error: Assert.All() Failure: 1 out of 2 items in the collection did not pass.",
            "            [1]: Item:  2", "                 Error: x is 2", "[1]: Item:  [3, 4]",
            "     Error: Assert.All() Failure: 2 out of 2 items in the collection did not pass.",
            "            [0]: Item:  3", "                 Error: x is 3", "            [1]: Item:  4",
            "                 Error: x is 4"),
         "Assert.All() Failure: 2 out of 2 items in the collection did not pass. | [0]: Item: [1, 2] | "
         "Error: Assert.All() Failure: 1 out of 2 items in the collection did not pass."),
        ("an exception of another type, which xunit carries on a `----` line the run ends at", (
            "Assert.Throws() Failure: Exception type was not an exact match",
            "Expected: typeof(System.InvalidOperationException)", "Actual:   typeof(System.ArgumentException)",
            "---- System.ArgumentException : the value (Parameter 'x')"),
         "Assert.Throws() Failure: Exception type was not an exact match | "
         "Expected: typeof(System.InvalidOperationException) | Actual: typeof(System.ArgumentException)"),
        ("an assertion a carrier carries, its header on a `----` line", (
            "System.TypeInitializationException : The type initializer for 'N.Char' threw an exception.",
            "---- Assert.Equal() Failure: Collections differ", "                ↓ (pos 1)", 'Expected: ["a", "b"]',
            'Actual:   ["a", "c"]', "                ↑ (pos 1)"),
         'Assert.Equal() Failure: Collections differ | Expected: ["a", "b"] | Actual: ["a", "c"]'),
        ("an assertion an AggregateException carries, the header and its lines also inside the carrier's own first line", (
            "System.AggregateException : One or more errors occurred. (Assert.Equal() Failure: Values differ",
            "Expected: 1", "Actual:   2)", "---- Assert.Equal() Failure: Values differ", "Expected: 1", "Actual:   2"),
         "Assert.Equal() Failure: Values differ | Expected: 1 | Actual: 2"),
    )
    for shape, lines, want in shapes:
        got = says(*lines)
        arm(f"failure_cause: {shape}: the header and the lines that say what it compared, in one line, the marks and "
            "the padding left out", got == want, repr(got))
    stands_alone = (("Assert.Single() Failure: The collection was empty",), ("Assert.NotEmpty() Failure: Collection was empty",),
                    ("Assert.Equal() Failure: Values differ",), ("Assert.Equal() Failure: Values differ", "↓ (pos 0)"),
                    ("Assert.True() Failure", "Expected: True", "Actual:   False"),
                    ("Assert.False() Failure", "Expected: False", "Actual:   True"))
    arm("failure_cause: a header that stands alone names no cause: nothing under it, only a mark, or the lines that "
        "restate a header that gives no way (Assert.True, Assert.False)",
        [says(*lines) for lines in stands_alone] == [None] * len(stands_alone), repr([says(*lines) for lines in stands_alone]))
    every = [line for i in range(40) for line in (f"{f'[{i}]:':<5} Item:  {i}", "      Error: Assert.Equal() Failure: Values differ",
                                                  "             Expected: -1", f"             Actual:   {i}")]
    got = says("Assert.All() Failure: 40 out of 40 items in the collection did not pass.", *every)
    arm("failure_cause: an Assert.All that fails on every item: the first item's lines alone, not a cut over the forty",
        got == "Assert.All() Failure: 40 out of 40 items in the collection did not pass. | [0]: Item: 0 | "
               "Error: Assert.Equal() Failure: Values differ | Expected: -1 | Actual: 0", repr(got))
    many = lambda tag: "[" + ", ".join(f'"{tag}{i:03}"' for i in range(100)) + "]"   # noqa: E731  (far past CAUSE_CHARS)
    got = says("Assert.Equal() Failure: Collections differ", "Expected: " + many("a"), "Actual:   " + many("b"))
    parts = (got or "").split(_JOIN)
    arm("failure_cause: two collections far longer than CAUSE_CHARS: the cause is CAUSE_CHARS long, the header whole, "
        "and the expected and the actual each keep their start in an equal share, an ellipsis where they were cut",
        got is not None and len(got) == CAUSE_CHARS and [len(p) for p in parts] == [42, 176, 176]
        and parts[0] == "Assert.Equal() Failure: Collections differ" and parts[1].startswith('Expected: ["a000", "a001", ')
        and parts[2].startswith('Actual: ["b000", "b001", ') and parts[1].endswith("…") and parts[2].endswith("…"), repr(got))
    got = says("Assert.Contains() Failure: Item not found in collection", "Collection: " + many("a"), "Not found:  99")
    parts = (got or "").split(_JOIN)
    arm("failure_cause: a short line beside a long one keeps its whole length and the long one takes what it leaves",
        got is not None and len(got) == CAUSE_CHARS and [len(p) for p in parts] == [55, 326, 13]
        and parts[2] == "Not found: 99" and parts[1].startswith('Collection: ["a000", "a001", ') and parts[1].endswith("…"),
        repr(got))
    header = "Assert.Equal() Failure: Values differ"
    fit = CAUSE_CHARS - len(header) - len(_JOIN) - len("Expected: ")
    whole, cut = says(header, "Expected: " + "x" * fit), says(header, "Expected: " + "x" * (fit + 1))
    arm("failure_cause: a cause of exactly CAUSE_CHARS characters is whole, and one character more is cut to CAUSE_CHARS "
        "with the header whole",
        whole == f"{header} | Expected: {'x' * fit}" and len(whole) == CAUSE_CHARS
        and cut == f"{header} | Expected: {'x' * (fit - 1)}…" and len(cut) == CAUSE_CHARS, f"{whole!r} {cut!r}")

    # THE REAL TREE (these three audits). Each must
    # also SEE its population: a scan that stopped seeing the callers, writers or readers it names would report a clean
    # tree over nothing.
    sites, offenders = audit_callers(REPO)
    want_sites = ("scripts/battery.sh", "scripts/gate_host.py", "scripts/gen-diagnostics-doc.ps1",
                  "scripts/spec/record_verdicts.py", "scripts/abi_pin.py", ".github/workflows/build-and-test.yml")
    arm("arm (6), the real tree: every `dotnet test` caller under scripts/ and .github/workflows/ runs scrubbed, and the "
        "audit sees the callers DESIGN-test-build-ci.md §3.14.3 names",
        not offenders and all(s in sites for s in want_sites),
        f"offenders {offenders}; missing {[s for s in want_sites if s not in sites]}")
    seen, bad = audit_trx_writers(REPO)
    want_writers = ("scripts/gate_host.py  TestResults/build-local", "scripts/linux-gate.sh  TestResults/linux-gate",
                    "scripts/battery.sh  -")
    arm("the real tree: every live tool that writes a trx file is a TRX_WRITERS row (PB3155), and the audit sees the "
        "gate, the Linux gate and the battery",
        not bad and all(any(f"  writer  {w}  " in s for s in seen) for w in want_writers), f"{bad} {seen}")
    seen, bad = audit_trx_readers(REPO)
    want_readers = ("  trx-schema  scripts/test_population.py  parses XML", "  trx-schema  scripts/selftests/gate/test_runs_and_locks.py  no XML parser",
                    "  trx-schema  scripts/profile-test-parallelism.py  no XML parser")
    arm("the real tree: every live tool reads a trx file through trx_root (PB3661), and the audit sees the one reader "
        "and the tools that only name the schema", not bad and all(w in seen for w in want_readers), f"{bad} {seen}")

    # THE FILTERED-RUN AUDIT: planted,
    # then the real tree, whose scan must see the filtered runs it names.
    planted = scratch_dir("filtered-runs-")
    try:
        run = f"dotnet test X.csproj {_FILTER_FLAG} \"FullyQualifiedName~A\""
        files = {
            "scripts/bare.ps1": f"{run}\n",
            "scripts/guarded.ps1": f"python scripts/{FILTER_GUARD} {_FILTER_FLAG} A --filtered X\n{run}\n",
            "scripts/banner.sh": f"# python scripts/{FILTER_GUARD} is what guards it\n{run}\n",
            "scripts/talks.sh": f"# {run}\necho done\n",
            "scripts/hooks/quotes.py": f"SHAPES = ['{run}']\n",
            f"scripts/{FILTER_GUARD}": f"\"\"\"{run}\"\"\"\n",
            ".github/workflows/ci.yml": (
                "jobs:\n  open:\n    runs-on: x\n    steps:\n      - run: " + run + "\n"
                "  shard:\n    runs-on: x\n    steps:\n      - run: python3 " + MECHANISM + " list --out l\n"
                "      - run: " + run + " --logger \"" + TRX_LOGGER_MARK + "s.trx\"\n      - uses: " + UPLOAD_ACTION + "\n"
                "  guarded:\n    runs-on: x\n    steps:\n      - run: python3 scripts/" + FILTER_GUARD + " a\n"
                "      - run: " + run + "\n"
                "  gate:\n    runs-on: x\n    steps:\n      - uses: " + DOWNLOAD_ACTION + "\n"
                "      - run: python3 " + MECHANISM + " check --leg Linux --assembly A --listing l --trx s.trx\n"),
        }
        for rel, text in files.items():
            (planted / rel).parent.mkdir(parents=True, exist_ok=True)
            (planted / rel).write_text(text, encoding="utf-8", newline="\n")
        got = audit_filtered_runs(planted)
        arm("the filtered-run audit: a filtered run with no guard is an offender, in a script and in a CI job; a guarded "
            "one, the sharded form and a run only a comment names are not; a comment naming the guard is no guard; the "
            "guard and the hooks are out of scope",
            got == (["scripts/banner.sh", "scripts/bare.ps1", "scripts/guarded.ps1"],
                    ["ci.yml:open", "ci.yml:shard", "ci.yml:guarded"],
                    ["scripts/banner.sh", "scripts/bare.ps1", "ci.yml job 'open'"]), str(got))
        workflow = files[".github/workflows/ci.yml"]
        union = (shard_union_checks(workflow), shard_union_checks(workflow.replace(" --trx s.trx", " | grep -c x")),
                 len(shard_union_checks(workflow.replace(DOWNLOAD_ACTION, "./elsewhere"))),
                 any("names no --leg" in m for m in shard_union_checks(workflow.replace(" --leg Linux", ""))))
        arm("the shards' exemption holds while a job checks their union reading --listing and --trx at its step; a "
            "missing job, a missing half, a `grep -c` count and a missing --leg are each named",
            union == ([], ["the `gate` job's union check does not read --trx",
                           "the `gate` job's union check counts with `grep -c`"], 1, True),
            str(union))
    finally:
        remove_tree(planted)
    sites, job_sites, offenders = audit_filtered_runs(REPO)
    arm("the real tree: every filtered `dotnet test` under scripts/ and in CI asserts its population (the guard, or the "
        "shards' union), and the scan sees the filtered runs it names and at least one CI job",
        not offenders and all(s in sites for s in FILTER_SITES) and bool(job_sites),
        f"offenders {offenders}; sites {sites}; jobs {job_sites}")
    union = shard_union_checks((REPO / ".github" / "workflows" / "build-and-test.yml").read_text(encoding="utf-8"))
    arm("the real tree: a CI job still checks the shards' union against the listing, reading both halves", not union,
        str(union))

    for name, passed, detail in results:
        print(f"  {'PASS' if passed else 'FAIL'}  {name}" + ("" if passed or not detail else f"\n        {detail}"))
    failed = sum(1 for _, passed, _ in results if not passed)
    print(f"=== test_population SELF-TEST: {'PASS' if failed == 0 else f'FAIL ({failed})'} "
          f"({len(results)} arms) ===")
    return RC_EXACT if failed == 0 else RC_RED


# ── the command line ──────────────────────────────────────────────────────────────────────────────────────────


def main(argv: list[str]) -> int:
    if argv[:1] == ["scrubbed"]:
        if len(argv) < 2:
            print("test_population.py scrubbed: no command given", file=sys.stderr)
            return RC_ERROR
        # Not exec: on Windows os.exec* does not replace the process, and the caller waits on OUR exit code.
        return subprocess.run(argv[1:], env=scrubbed_env()).returncode
    if argv[:1] == ["--self-test"]:
        return self_test()

    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("check", help="assert the trx files' union is exactly the discovered population")
    c.add_argument("--label", required=True)
    source = c.add_mutually_exclusive_group(required=True)
    source.add_argument("--project", help="list the population now, scrubbed (the project must be built)")
    source.add_argument("--listing", nargs="+", help="saved `--list-tests` output(s) — several must agree")
    c.add_argument("--configuration", help="with --project: the configuration that was built")
    c.add_argument("--save-listing", help="with --project: also write the raw listing here")
    c.add_argument("--trx", nargs="+", required=True)
    c.add_argument("--stopped-early", action="store_true", help="the run stopped at a red: short = NOT RUN")
    c.add_argument("--method", help="check only the listed cases of this test method (a run filtered to it)")
    c.add_argument("--assembly", help="with --leg: the test assembly's key (Conformance, Unit, ...) these shards ran")
    c.add_argument("--leg", choices=one_leg_families.LEGS,
                   help="with --assembly: the OS leg these shards ran on; the one-leg families declared for the other "
                        "leg must not have run (tests/_shared/one-leg-families.json, kb/Work PB6592)")
    ls = sub.add_parser("list", help="write a project's scrubbed `--list-tests` output to a file")
    ls.add_argument("--project", required=True)
    ls.add_argument("--configuration")
    ls.add_argument("--out", required=True)
    sub.add_parser("audit-callers", help="every `dotnet test` caller scrubs (DESIGN-test-build-ci.md §3.14.4 arm 6)")
    sub.add_parser("audit-trx-writers", help="every live tool that writes a trx file has its TRX_WRITERS row (PB3155)")
    sub.add_parser("audit-trx-readers", help="every live tool reads a trx file through trx_root (kb/Work PB3661)")
    args = ap.parse_args(argv)

    try:
        if args.cmd == "list":
            names, raw = list_population(args.project, args.configuration)
            Path(args.out).write_text(raw, encoding="utf-8", newline="\n")
            print(f"test_population: {sum(names.values()):,} cases listed for {args.project} -> {args.out}")
            return RC_EXACT
        if args.cmd == "audit-trx-writers":
            seen, bad = audit_trx_writers(REPO)
            print("\n".join([*seen, *bad, f"=== TRX WRITER AUDIT: {'CLEAN' if not bad else f'{len(bad)} OFFENDER(S)'} ==="]))
            return RC_EXACT if not bad else RC_RED
        if args.cmd == "audit-trx-readers":
            seen, bad = audit_trx_readers()
            print("\n".join([*seen, *bad, f"=== TRX READER AUDIT: {'CLEAN' if not bad else f'{len(bad)} OFFENDER(S)'} ==="]))
            return RC_EXACT if not bad else RC_RED
        if args.cmd == "audit-callers":
            sites, offenders = audit_callers()
            for s in sites:
                print(f"  site  {s}")
            for o in offenders:
                print(f"  ⛔ {o}")
            if not sites:
                print("=== CALLER AUDIT: ERROR — found no `dotnet test` caller at all; the scan is broken ===")
                return RC_ERROR
            print(f"=== CALLER AUDIT: {'CLEAN' if not offenders else f'{len(offenders)} UNSCRUBBED'} — "
                  f"{len(sites)} site(s) run `dotnet test` ===")
            return RC_EXACT if not offenders else RC_RED
        if args.project:
            listed, raw = list_population(args.project, args.configuration)
            if args.save_listing:
                Path(args.save_listing).write_text(raw, encoding="utf-8", newline="\n")
        else:
            if args.configuration or args.save_listing:
                ap.error("--configuration and --save-listing go with --project")
            listed = read_listings(args.listing)
        if args.method:
            listed = of_method(listed, args.method)
        if bool(args.assembly) != bool(args.leg):
            ap.error("--assembly and --leg go together")
        one_leg = (OneLeg(args.assembly, args.leg, one_leg_families.read()) if args.leg else None)
        result = check(args.label, listed, args.trx, args.stopped_early, one_leg=one_leg)
    except (PopulationError, one_leg_families.DeclarationError) as e:
        print(f"=== POPULATION {getattr(args, 'label', '')}: ERROR — the check could not run: {e} ===")
        return RC_ERROR
    print("\n".join(result.report()))
    return RC_EXACT if result.exact else RC_RED


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
