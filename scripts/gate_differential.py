#!/usr/bin/env python3
"""gate_differential.py - THE PROGRAM DIFFERENTIAL (step 10 of DESIGN-test-build-ci.md section
3.14.13): which Conformance cases a local gate need not run because each is BYTE-IDENTICAL IN EVERY INPUT to a case that
already passed on this host.

    python scripts/gate_differential.py status [--tree <tree>]   # the harness key at a tree

A CASE IS CARRIED, never run, exactly when this gate computed for it a CASE DIGEST and the one store carries the key
its HARNESS KEY and case digest make (THE STORE below). Both are digests of inputs, never of names or time:

  * the HARNESS KEY (`harness_key`) covers every input of the Conformance target whose class is `everything`
    (scripts/build_targets.json `differential`: the runtime, the harness, the build, the suite's adapters and profiles),
    the target's facets (platform, configuration, toolchain), the suite manifest's content that is no case's entry, and
    the differential's own inputs (the capture's host, this file, the classification). Any change there is a new harness
    key, where no pass is recorded yet: the whole population runs. An `uncarried` input (no carried case
    reads it, only tests of no carried family, which always run) is in neither key.
  * the CASE DIGEST (`case_digests`) of one listed case of a carried family covers its theory and row (edition, id), its
    manifest entry as the generator wrote it, the blob of every file that entry names (source, data, expected output),
    and the oracle's three digests of the compile the theory performs (`WiseOwl.Cobol.ArchOracle digests`): the emitted
    C#, the diagnostic stream, and the PROGRAM BYTES (the assembly and its runtime configuration). A `program`-class input
    (the compiler, src/ less the runtime) reaches a carried case only through those, a `case`-class input (a test's own
    folder and sidecars) only through its entry and its named files.

So a case runs when its program or diagnostics changed, when a file it names or its entry changed, when it is new, and
when no pass stands at the harness key; and every case NOT of a carried family (`FAMILIES`) runs, as does every case the
digest rule cannot name exactly (a truncated display name, a multi-unit or server test, a flagged test, a compile that
threw in the capture, a program that reads the compile clock, whose bytes differ every compile).

THE STORE is the one store (`keys.Store`, DESIGN-pipeline.md 5.2). Each carried case is a case of the
`conformance-carried` family, keyed by its declaration (`CaseKeys.case`: the facets, the HARNESS KEY, its own inputs as
EXPECTED and its CASE DIGEST as OWN, with the key code and the host's environment the Keyer adds); it is CARRIED when
the carry rule holds at that key (a PASS and no unnamed red). Every case a gate RAN is recorded from its host's trx
(`Differ.record`), PASS or RED, whatever the host's verdict, while the Conformance target's key did not move: so a red
run's passed cases, and those of a run an audit stopped after the Conformance host had written its trx, carry into the
next gate, and a red at a key keeps the case running there until a kb/Work defect names it. A family suspended by a KEY
DEFECT (`keys.Suspensions`) keys every case at the target's floor instead.

THE SAMPLING (DESIGN-pipeline.md 5.2, the nets): the selection is `keys.decide`, so a seeded `keys.SAMPLE_RATE` of the
carried cases (`keys.sample`, seeded by the gate's head) runs uncarried. A case the sampling drew that comes back RED
where its key carried is a KEY DEFECT (`keys.key_defects`): the gate says so at once and journals it (`keys.KeyDefects`)
for the key-defect step, which files it and suspends its family.

THE CAPTURES are the same store's `conformance-capture` family (`CaseKeys.capture`: the facets and, as OWN, the
COMPILER KEY with the case's own inputs): one observation per compile, its detail the oracle's digests, recorded when
the compile is made, so a gate compiles only what no earlier compile at the same key made.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
import time
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable, Mapping

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
import buildgraph  # noqa: E402  - THE targets and their keys (kb/Work PB5218)
import lane_classification  # noqa: E402
from gate_verdict import PREFLIGHT_PREFIX  # noqa: E402
from pipeline import keys  # noqa: E402  - THE one store, its keys and its carry rule (DESIGN-pipeline.md 5.2)
from test_population import UnreadableTrx, passed_cases, red_cases  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

#: The version of the harness key's and the case digest's composition: a change to either is a change of this.
SCHEMA = b"program-differential 1"
#: The assembly whose cases are carried, and its target in the targets file.
ASSEMBLY = "Conformance"
#: The suite manifest a carried case's entry is read from (the generator's output, `conformance-suite`).
SUITE_MANIFEST = ("wiseowl", "manifest.json")
#: Where a manifest entry's paths are relative to (SuiteManifest.Root).
SUITE_ROOT = "conformance-suite/"
#: The family of a carried case and of a capture row in the one store (`keys.DECLARATIONS`).
CARRIED_FAMILY = "conformance-carried"
CAPTURE_FAMILY = "conformance-capture"
#: The program "digest" the capture writes for a compilation that read the compile clock (ArchOracle.ClockProgram):
#: its bytes differ every compile, so such a case is never carried.
CLOCK = "clock"
#: The program "digest" of a compilation that read another ambient input (ArchOracle.AmbientProgram): never carried.
AMBIENT = "ambient"
#: The capture's file in the gate's run directory.
DIGESTS_FILE = "oracle-digests.tsv"

_ARG = r'"([^"\\]+)"'
#: The two theories whose cases the differential carries (the suite's), each in every partition class of the suite.
_SUITE_CLASS = r"WiseOwl\.Cobol\.Tests\.Conformance\.ConformanceSuiteTests_P\d+\."
_SUITE_THEORY = "SuiteTest_IsNoWorseThanItsVerdictAllows"
_REFUSAL_THEORY = "WiseOwlRefusal_RefusesTheSourceWithItsDiagnostic"
#: A listed display name of either carried theory, whatever its row (a truncated one too): the cases the conversion
#: oracle's digests cover, which scripts/preflight.py's compile-through classes leave out.
CARRIED_THEORY = re.compile(_SUITE_CLASS + rf"(?:{_SUITE_THEORY}|{_REFUSAL_THEORY})\(")
#: THE CARRIED FAMILIES: a listed display name -> (family, edition, id). A name no pattern matches exactly (another
#: theory, a truncated argument `"..."...`) is never carried.
FAMILIES = (
    ("suite", re.compile(_SUITE_CLASS + rf"{_SUITE_THEORY}\(edition: {_ARG}, id: {_ARG}\)"), ("edition", "id")),
    ("refusal", re.compile(_SUITE_CLASS + rf"{_REFUSAL_THEORY}\(id: {_ARG}, edition: {_ARG}\)"), ("id", "edition")),
)
#: The fields of an entry the rule understands, by family: an entry holding any other (a multi-unit test's `build`, a
#: server test's `servers`, a flagged test's `control` and `line`, a field a later generator adds) is not carried.
ENTRY_FIELDS = {
    "suite": frozenset({"id", "clause", "source", "source-format", "rules", "files", "requires", "words", "expect",
                        "implementor-defined", "expected-output", "tree", "portable", "in-suite", "options"}),
    "refusal": frozenset({"source", "source-format", "files", "options", "refuse-at", "expect"}),
}


class DifferentialError(RuntimeError):
    """The differential cannot select: the selection is not made, and the whole population runs."""


def _blob(raw: bytes) -> str:
    """A `git ls-tree` entry's object id."""
    return raw.split(b"\t", 1)[0].split()[2].decode("ascii")


def manifest_path(suite_dir: Path) -> Path:
    return suite_dir.joinpath(*SUITE_MANIFEST)


def read_manifest(suite_dir: Path) -> dict:
    try:
        return json.loads(manifest_path(suite_dir).read_text(encoding="utf-8"))
    except (OSError, ValueError) as e:
        raise DifferentialError(f"the suite manifest {manifest_path(suite_dir)} could not be read ({e})") from None


def _canonical(value: object) -> bytes:
    return json.dumps(value, sort_keys=True, ensure_ascii=False, separators=(",", ":")).encode("utf-8")


def harness_key(target: buildgraph.TestTarget, entries: list[tuple[bytes, str]], facets: Mapping[str, str],
                manifest: dict, host_facts: str) -> str:
    """THE HARNESS KEY (module doc): every `everything`-class entry the target's key covers, its facets, the differential's
    own inputs and the manifest's non-case content. A path the target's key covers that the classification does not class
    counts as `everything` (load_targets refuses that graph, so it never happens)."""
    diff = target.differential
    if diff is None:
        raise DifferentialError(f"{target.name} has no differential classification (scripts/build_targets.json)")
    h = hashlib.sha256(SCHEMA + b"\0harness\0" + _canonical({f: facets[f] for f in target.facets}) + b"\0")
    for raw, path in entries:
        if target.matches(path) and diff.class_of(path) in ("everything", None):
            h.update(b"input\0" + raw + b"\0")
        if any(lane_classification.under(path, p) for p in diff.inputs):
            h.update(b"own\0" + raw + b"\0")
    h.update(b"suite\0" + _canonical({k: v for k, v in manifest.items() if k not in ("editions", "diagnostics")}))
    h.update(b"\0host\0" + host_facts.encode("utf-8"))
    return h.hexdigest()


def read_digests(path: Path) -> dict[str, tuple[str, str, str, str]]:
    """The capture (`WiseOwl.Cobol.ArchOracle digests`): oracle id -> (C#, diagnostics, program) digests. A malformed file
    is a DifferentialError: nothing is carried from it."""
    try:
        text = path.read_text(encoding="utf-8")
    except OSError as e:
        raise DifferentialError(f"the capture {path} could not be read ({e})") from None
    rows: dict[str, tuple[str, str, str, str]] = {}
    for line in text.splitlines():
        if not line:
            continue
        parts = line.split("\t")
        if len(parts) != 6:
            raise DifferentialError(f"the capture {path} has a malformed line: {line[:120]!r}")
        rows[parts[0]] = (parts[2], parts[3], parts[4], parts[5])
    if not rows:
        raise DifferentialError(f"the capture {path} names no case")
    return rows


@dataclass
class Inputs:
    """The OWN INPUTS of each listed case the rule can name exactly: listed name -> (its oracle id, the digest of its
    theory, row, manifest entry and named files' blobs); and why each other listed case cannot be carried."""
    by_name: dict[str, tuple[str, str]] = field(default_factory=dict)
    uncarriable: Counter = field(default_factory=Counter)

    def oracle_ids(self) -> dict[str, str]:
        """oracle id -> its case's own-input digest: what a capture must hold for this listing."""
        return dict(self.by_name.values())


@dataclass
class Digests:
    """The case digests of one listing: listed name -> its digest, for each case the rule can name exactly, and its own
    inputs' digest (`own`); and why each other listed case cannot be carried (reason -> count)."""
    by_name: dict[str, str] = field(default_factory=dict)
    uncarriable: Counter = field(default_factory=Counter)
    own: dict[str, str] = field(default_factory=dict)


def _family(name: str) -> tuple[str, str, str] | None:
    for family, pattern, order in FAMILIES:
        if m := pattern.fullmatch(name):
            args = dict(zip(order, m.groups()))
            return family, args["edition"], args["id"]
    return None


def case_inputs(listed: Counter, manifest: dict, blobs: Mapping[str, str]) -> Inputs:
    """Each listed case's own inputs (module doc), or the reason it has none. `blobs`: tracked path -> blob id at the
    measured tree."""
    out = Inputs()
    editions = manifest.get("editions") or {}
    tests = {ed: {t.get("id"): t for t in ts} for ed, ts in editions.items() if isinstance(ts, list)}
    refusals = manifest.get("diagnostics") or {}
    for name, count in listed.items():
        fam = _family(name)
        if fam is None:
            out.uncarriable["not a carried family"] += count
            continue
        if count != 1:
            out.uncarriable["listed more than once"] += count
            continue
        family, edition, case_id = fam
        if family == "suite":
            entry, oracle_id = tests.get(edition, {}).get(case_id), f"suite/{edition}/{case_id}"
            named = [entry.get("source"), *(entry.get("files") or []), *(entry.get("expected-output") or {}).values()] \
                if isinstance(entry, dict) else []
            plain = isinstance(entry, dict) and entry.get("expect") == "accept"
        else:
            entry, oracle_id = refusals.get(case_id), f"refusal/{case_id}@{edition}"
            named = [entry.get("source"), *(entry.get("files") or [])] if isinstance(entry, dict) else []
            plain = isinstance(entry, dict)
        if not isinstance(entry, dict):
            out.uncarriable["no manifest entry"] += 1
            continue
        if not plain or set(entry) - ENTRY_FIELDS[family]:
            out.uncarriable["an entry the rule does not carry (build steps, servers, a flag test)"] += 1
            continue
        files = []
        for p in sorted({str(p) for p in named}):
            blob = blobs.get(SUITE_ROOT + p)
            if blob is None:
                files = None
                break
            files.append(f"{p}\0{blob}")
        if files is None:
            out.uncarriable["a file its entry names is not tracked"] += 1
            continue
        own = hashlib.sha256(SCHEMA + b"\0own\0" + "\0".join([family, edition, case_id]).encode("utf-8")
                             + b"\0entry\0" + _canonical(entry) + b"\0files\0" + "\0".join(files).encode("utf-8"))
        out.by_name[name] = (oracle_id, own.hexdigest())
    return out


def case_digests(inputs: Inputs, oracle: Mapping[str, tuple[str, str, str, str]],
                 exists: Callable[[str], bool]) -> Digests:
    """Each case's digest: its own inputs and the oracle's digests of its compile (C#, diagnostics, program, and the
    paths outside its directory it probed and did not find). A case has none when its compile threw, read the compile
    clock, read another AMBIENT input (the environment, the repository, a file outside its own directory: the compile's
    one record of them is CompilationInputs, ArchOracle.Ambient), or when one of its absent probes now `exists` (a library
    text appeared where the compile found none, so the same compile would now resolve otherwise)."""
    out = Digests(uncarriable=Counter(inputs.uncarriable))
    for name, (oracle_id, own) in inputs.by_name.items():
        digests = oracle.get(oracle_id)
        if digests is None or "!" in digests[:3]:
            out.uncarriable["no digest of its compile"] += 1
            continue
        if digests[2] == CLOCK:
            out.uncarriable["its program reads the compile clock (WHEN-COMPILED)"] += 1
            continue
        if digests[2] == AMBIENT:
            out.uncarriable["its compile read an ambient input (the environment, the repository, a file outside its directory)"] += 1
            continue
        if any(exists(p) for p in digests[3].split("|") if p):
            out.uncarriable["a path its compile probed and did not find now exists"] += 1
            continue
        out.by_name[name] = hashlib.sha256(SCHEMA + b"\0case\0" + own.encode("ascii") + b"\0"
                                           + "\0".join(digests).encode("utf-8")).hexdigest()
        out.own[name] = own
    return out


def compiler_key(target: buildgraph.TestTarget, entries: list[tuple[bytes, str]], harness: str) -> str:
    """THE CAPTURE'S KEY: the harness key and every `program`-class entry the target's key covers. A capture row at this
    key, for a case whose own inputs are unchanged, is the compile this tree would make (the compile reads the compiler,
    the harness and the case's own inputs, nothing else), so it is reused instead of compiled again."""
    diff = target.differential
    h = hashlib.sha256(SCHEMA + b"\0compiler\0" + harness.encode("ascii") + b"\0")
    for raw, path in entries:
        if target.matches(path) and diff is not None and diff.class_of(path) == "program":
            h.update(raw + b"\0")
    return h.hexdigest()


@dataclass(frozen=True)
class CaseKeys:
    """THE KEYS OF ONE GATE'S CARRIED CASES AND CAPTURES in the one store (module doc): the tree's Keyer (its key code,
    the host's environment, the suspended families), the Conformance target's floor, the facets, and the harness and
    compiler keys."""
    keyer: keys.Keyer
    floor: str
    facets: str
    harness: str
    compiler: str

    def case(self, name: str, own: str, digest: str) -> keys.Key:
        return self.keyer.narrowed(name, CARRIED_FAMILY, self.floor, {
            keys.Part.FACETS: self.facets, keys.Part.HARNESS: self.harness, keys.Part.EXPECTED: own,
            keys.Part.OWN: digest})

    def capture(self, oracle_id: str, own: str) -> keys.Key:
        return self.keyer.narrowed(oracle_id, CAPTURE_FAMILY, self.floor, {
            keys.Part.FACETS: self.facets, keys.Part.OWN: f"{self.compiler}:{own}"})


def stored_capture(store: keys.Store, key: keys.Key) -> tuple[str, str, str, str] | None:
    """The oracle's four digests the newest capture at `key` recorded, or None."""
    for o in reversed(store.observations(key)):
        d = o.detail.get("digests") if o.outcome is keys.Outcome.PASS else None
        if isinstance(d, list) and len(d) == 4 and all(isinstance(x, str) for x in d) and "!" not in d[:3]:
            return (d[0], d[1], d[2], d[3])
    return None


@dataclass
class Selection:
    """What the differential decided for one gate's Conformance listing: the harness key, every case digest and key, the
    cases CARRIED (the carry rule holds at their key: listed name -> 1), and how many ran by which rule."""
    harness: str
    digests: Digests
    stands: bool                       # some case's key holds an observation
    carried: Counter = field(default_factory=Counter)
    runs: Counter = field(default_factory=Counter)   # reason -> count of the cases that run
    captured: "Captured | None" = None   # the capture it selected on
    compiler: str = ""
    keys: dict[str, keys.Key] = field(default_factory=dict)   # listed name -> its key in the one store
    sampled: set[str] = field(default_factory=set)   # carried cases the sampling drew: they run uncarried

    def describe(self) -> str:
        why = ", ".join(f"{n:,} {r}" for r, n in self.runs.most_common())
        return (f"program differential (kb/Work PB4333): harness key {self.harness[:12]}, "
                f"{sum(self.carried.values()):,} case(s) carried as byte-identical to a passed case, "
                f"{sum(self.runs.values()):,} run ({why or 'none'})")

    def record(self) -> dict:
        return {"harness": self.harness, "stands": self.stands, "carried": sum(self.carried.values()),
                "sampled": len(self.sampled),
                "digested": len(self.digests.by_name), "ran": dict(self.runs), "compiler": self.compiler,
                "compiles": {"reused": self.captured.reused, "compiled": self.captured.compiled} if self.captured else {}}


#: Why a case runs (`select`): the carry rule's two reasons, and the sampling's.
NOT_CARRIED = ("its key does not carry (no PASS there, an unnamed red there, or its program, diagnostics, entry or "
               "files changed)")
UNOBSERVED = "no observation at its key (it is new, or what it reads changed)"
SAMPLED = f"carried, drawn by the sampling ({keys.SAMPLE_RATE:.0%} of the carried cases run uncarried)"


def select(case_keys: CaseKeys, digests: Digests, store: keys.Store, seed: str,
           rate: float = keys.SAMPLE_RATE) -> Selection:
    """THE SELECTION (`keys.decide`): a case is carried when the carry rule holds at its key, unless the sampling seeded
    by `seed` (the gate's head) draws it; every other case runs, by its reason."""
    sel = Selection(case_keys.harness, digests, False, compiler=case_keys.compiler)
    sel.runs.update(digests.uncarriable)
    sel.keys = {name: case_keys.case(name, digests.own[name], digest) for name, digest in digests.by_name.items()}
    for name, d in keys.decide(sel.keys, store, seed, rate).items():
        sel.stands = sel.stands or d.sampled or not d.runs or d.why != keys.NO_OBSERVATION
        if not d.runs:
            sel.carried[name] = 1
            continue
        if d.sampled:
            sel.sampled.add(name)
        sel.runs[SAMPLED if d.sampled else UNOBSERVED if d.why == keys.NO_OBSERVATION else NOT_CARRIED] += 1
    return sel


@dataclass
class Prepared:
    """The differential at one gate's measured tree before any host: the keys of its cases and captures, the suite
    manifest and the tree's blobs the case digests read."""
    keys: CaseKeys
    manifest: dict
    blobs: dict[str, str]

    @property
    def harness(self) -> str:
        return self.keys.harness

    @property
    def compiler(self) -> str:
        return self.keys.compiler


@dataclass
class Captured:
    """One gate's capture of its listing: oracle id -> (own-input digest, digests), how many compiles it reused from the
    store and how many it made."""
    rows: dict[str, tuple[str, tuple[str, str, str, str]]]
    reused: int
    compiled: int


class Differ:
    """THE GATE'S COLLABORATOR (the shape of `gate_generated.Generations`): it returns what it found and
    never calls back into `Gate`. Every failure is said and leaves the selection unmade, so the whole population runs:
    the differential can only ever carry less, never decide a verdict."""

    def __init__(self, host, say):
        self.host, self.say = host, say

    def prepare(self, out, facets: Mapping[str, str], handed: Mapping[str, str]) -> Prepared | None:
        """The keys of the carried cases and captures at the measured tree with the suite the Conformance host is handed
        (`handed`); None (said) when they cannot be made."""
        target = self.host.targets().get(ASSEMBLY)
        suite = next(iter(handed.values()), None) if handed else None
        try:
            if target is None or suite is None or not out.tree or not out.keys.get(ASSEMBLY):
                raise DifferentialError("no Conformance target or key, no suite handed to its host, or no measured tree")
            manifest = read_manifest(Path(suite))
            entries = self.host.tree_entries(out.tree)
            harness = harness_key(target, entries, facets, manifest, self.host.run_facts())
            compiler = compiler_key(target, entries, harness)
            blobs = {p: _blob(raw) for raw, p in entries}
            store = self.host.store()
            keyer = keys.Keyer(keys.key_code_digest(blobs.get), keys.host_environment(),
                               frozenset(keys.Suspensions(store).suspended()))
            case_keys = CaseKeys(keyer, out.keys[ASSEMBLY], keys.canonical_digest({f: facets[f] for f in target.facets}),
                                 harness, compiler)
        except (DifferentialError, buildgraph.GraphError, keys.KeyRefused, OSError, ValueError, KeyError) as e:
            self.say(f"build-local: program differential not prepared ({e}); Conformance runs whole")
            return None
        self.say(f"build-local: program differential: harness key {harness[:12]}; the capture decides what "
                 "Conformance runs, case by case at its key in the one store (the other hosts start now)")
        return Prepared(case_keys, manifest, blobs)

    def capture(self, prepared: Prepared, inputs: Inputs, run: Path, spawn, handed: Mapping[str, str],
                say) -> Captured | None:
        """The digests of every compile `inputs` needs: a row the capture store holds at the compiler key for the same
        own inputs is reused, the rest are compiled (`Host.oracle_digests --only`, into `<run>/oracle-digests.tsv`). None
        (said through `say`: the gate's console, or the lines of work beside the hosts) when the capture failed."""
        t = time.monotonic()
        wanted = inputs.oracle_ids()
        store = self.host.store()
        rows = {i: (own, d) for i, own in wanted.items()
                if (d := stored_capture(store, prepared.keys.capture(i, own))) is not None}
        missing = sorted(i for i in wanted if i not in rows)
        try:
            if missing:
                ids = run / "oracle-ids.txt"
                ids.write_text("".join(f"{i}\n" for i in missing), encoding="utf-8", newline="\n")
                made = read_digests(self.host.oracle_digests(run / DIGESTS_FILE, spawn, dict(handed), ids))
                rows.update({i: (wanted[i], made[i]) for i in missing if i in made})
                for i in missing:
                    if i in made and "!" not in made[i][:3]:
                        store.record(prepared.keys.capture(i, wanted[i]), keys.Observation(
                            keys.Outcome.PASS, i, run=run.name, detail={"digests": list(made[i])}))
        except (DifferentialError, OSError) as e:
            say(f"build-local: program differential: the capture failed ({e}); nothing is carried")
            return None
        say(f"build-local: program differential: {len(rows) - len(missing):,} compile(s) reused from the capture at "
            f"compiler key {prepared.compiler[:12]}, {len(missing):,} compiled, in {time.monotonic() - t:.1f} s")
        return Captured(rows, len(rows) - len(missing), len(missing))

    def select(self, prepared: Prepared, captured: Captured | None, inputs: Inputs, say, seed: str) -> Selection | None:
        """The selection over the listing whose own inputs are `inputs`, its sampling seeded by `seed` (the gate's
        head), said through `say`; None when the capture failed."""
        if captured is None:
            return None
        oracle = {i: d for i, (_, d) in captured.rows.items()}
        sel = select(prepared.keys, case_digests(inputs, oracle, self.host.portable_exists), self.host.store(), seed,
                     self.host.sample_rate())
        sel.captured = captured
        say(f"build-local: {sel.describe()}")
        return sel

    def record(self, out, run: Path, selection: Selection | None) -> None:
        """EVERY CASE THIS GATE RAN, AT ITS KEY (module doc): each case with a key that its host's trx (the population's
        and the preflight's) shows PASSED or RED is recorded so, whatever the host's verdict, while the Conformance
        target's key did not move (`out.keys_end`); a case carried, or that no trx observed (a host stopped before it
        wrote one), records nothing. Said when not written; never changes the verdict."""
        if selection is None or not selection.keys:
            return
        k = out.keys.get(ASSEMBLY)
        if not k or out.keys_end.get(ASSEMBLY) != k:
            self.say(f"build-local: program differential: no case is recorded: Conformance's key moved while the gate ran "
                     f"({str(k)[:12]} at the start, {str(out.keys_end.get(ASSEMBLY) or 'unresolved')[:12]} at the end)")
            return
        trxs = [f for f in (run / f"{ASSEMBLY}.trx", run / f"{PREFLIGHT_PREFIX}{ASSEMBLY}.trx") if f.is_file()]
        try:
            passed, red = passed_cases(trxs), red_cases(trxs)
        except UnreadableTrx as e:
            self.say(f"build-local: program differential: no case is recorded ({e}); the verdict stands")
            return
        counts: Counter = Counter()
        found: list[keys.KeyDefect] = []
        try:
            store = self.host.store()
            for name, key in selection.keys.items():
                outcome = keys.Outcome.RED if name in red else keys.Outcome.PASS if name in passed else None
                if outcome is None or (name in selection.carried and outcome is keys.Outcome.PASS):
                    continue
                observation = keys.Observation(outcome, name, head=out.head or "", run=run.name)
                if name in selection.sampled:   # before it is recorded: the store as the sampling found it
                    found += keys.key_defects([(key, observation)], store)
                store.record(key, observation)
                counts[outcome.value] += 1
            for defect in found:
                keys.KeyDefects(store).add(defect, "sampling")
        except OSError as e:
            self.say(f"build-local: program differential: the cases were not all recorded ({e}); the verdict stands")
            return
        for defect in found:
            self.say(f"build-local: KEY DEFECT (DESIGN-pipeline.md 5.2): {defect.case}, drawn by the sampling, ran RED "
                     f"where its key carries a PASS (family {defect.family}, key {defect.key[:12]}); journaled for the "
                     f"key-defect step, which files it and suspends the family")
        if found:
            out.differential["key_defects"] = [d.case for d in found]
        out.differential["recorded"] = sum(counts.values())
        self.say(f"build-local: program differential: {counts['PASS']:,} passed and {counts['RED']:,} red case(s) "
                 f"recorded at their keys (harness key {selection.harness[:12]})")
        try:
            if pruned := store.prune():
                self.say(f"build-local: the one store pruned {pruned:,} key(s) no gate wrote for {keys.PRUNE_DAYS} days")
        except OSError as e:
            self.say(f"build-local: the one store was not pruned ({e}); the verdict stands")


def status_main(tree: str | None) -> int:
    """`status`: the harness key at a tree (HEAD's by default) with the suite the gate last generated in this worktree."""
    graph = buildgraph.load_targets()
    target = graph.by_assembly()[ASSEMBLY]
    suite = REPO / "TestResults" / "generated" / "conformance-suite"
    import gate_host  # noqa: PLC0415  (the host's facets: platform, configuration, toolchain)
    host = gate_host.Host(REPO)
    tools = host.toolchain()
    facets = {"platform": host.platform(), "configuration": gate_host.GATE_CONFIGURATION, "toolchain": tools.tools}
    entries = buildgraph.tree_entries(REPO, tree or "HEAD")
    h = harness_key(target, entries, facets, read_manifest(suite), host.run_facts())
    print(f"=== PROGRAM DIFFERENTIAL: harness key {h} at {tree or 'HEAD'} ===")
    return 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("status", help="the harness key at a tree")
    s.add_argument("--tree", help="a tree or commit (default HEAD)")
    args = ap.parse_args(argv)
    return status_main(args.tree)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
