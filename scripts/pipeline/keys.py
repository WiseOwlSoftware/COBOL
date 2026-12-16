#!/usr/bin/env python3
"""keys.py — INPUT KEYS: the key of a case, the store of every observation at a key, and the carry rule
(DESIGN-pipeline.md 5.2).

THE UNIT is the CASE: a test case, an audit, a self-test, a pin. Every case that may carry has a KEY, a digest of
everything it reads; its result is stored at its key, and a carryable result is not run again. A case with no declared
key RUNS, never carries (`decide` with no key).

THE PARTS OF A KEY (`Part`), each a digest the caller computes from its source, named in the design's table:
    FLOOR        the case's target key as `buildgraph.key` makes it: the target's declared inputs, the output digests of
                 its dependencies, its facets, less its stated exclusions
    FACETS       platform, configuration, toolchain (a narrowed key names them itself: it has no floor)
    ENVIRONMENT  the OS build, the .NET runtime and SDK builds, the culture and every `WISEOWL_COBOL_*` variable
                 (`environment`); never the working directory, so every checkout of one host shares its keys
    HARNESS      the test host project, `tests/_shared/`, the runner and adapter versions
    EXPECTED     the case's expected-output, data and manifest-entry files
    GIT          for a case that reads git state: the base commit and the refs it reads
    OWN          what a narrowing declaration puts in place of the floor (the program bytes of a carried Conformance case,
                 the contents of a self-test's traced reads)
    KEY_CODE     every file whose code decides a key (`KEY_CODE`: this module, the graph and its reads, the program
                 differential, the traced reads of a self-test, the door to git they read through): in EVERY key, put
                 there by the `Keyer`, never by a caller, so a change to the key code changes every key

THE FLOOR AND A NARROWING. A key is either AT THE FLOOR (`Keyer.floor`: FLOOR, ENVIRONMENT, KEY_CODE) or NARROWED by a
family's DECLARATION (`Keyer.narrowed`: the parts the declaration requires, ENVIRONMENT, KEY_CODE). Only a family in
`DECLARATIONS` may narrow, each naming the drift test that holds its declaration to what its cases read; a family the
nightly-read step found a KEY DEFECT in is SUSPENDED (`Suspensions`) and every key of it falls back to the floor, so
nothing more carries by the wrong declaration, until the defect's fix lands and `resume` lifts it.

THE STORE (`Store`) keeps EVERY observation at a key, never only the last: one JSON line per observation in
`<dir>/<two hex>/<key digest>.jsonl`, appended through the one opener of a shared file. An observation is PASS, RED or
UNJUDGED (no verdict: a host that died, a stop before the case ended; DESIGN-landing-pipeline.md rule 1), or NAMED: a
kb/Work defect that names the red and UNJUDGED observations before it. Its `detail` is what the family keeps with it (a
traced case's reads, a clock proof, a generation's output digest).

A TRACED FAMILY (a self-test, an audit) knows its key only after a run: its OWN part is the content of what the run read.
Its observations are therefore also INDEXED by case (`<dir>/cases/<two hex>/<case digest>.jsonl`, one key digest per
line), and `Store.history` lists the keys a case was observed at, newest first, so the family finds the recorded reads
that are unchanged on this tree and asks the carry rule at that key. The index keeps a case's newest HISTORY_KEEP keys:
recording past it removes the oldest key's file, which no later lookup reaches.

A TARGET RECORD (`target_key`, `Store.record_target`, `Store.target_record`) is what a whole target proved: a test
target's pass, a generated target's output digest (`buildgraph`'s targets). It is filed at the target's FLOOR alone, the
key `buildgraph.key` makes (the target's declared inputs, its dependencies' output digests and its facets), because it
is the one key the merge group computes on another host (DESIGN-pipeline.md 5.2 "The nets": target-level floor keys
only): an environment or key-code part would match no CI host. It is a PASS observation whose `detail` is the record, the
target's keys indexed as a traced case's are (TARGET_KEEP of them), so `target_records` lists them for the store ref
(`pipeline/store_ref.py`). `is_pass` is the one rule a record is accepted by, here and on the ref.

THE CARRY RULE (`carry`): a key carries only when it holds a PASS and every RED or UNJUDGED observation at it is named by a
kb/Work defect (rule 2 applied to the store). A red at a key, a flake included, keeps the case running at that key until
a defect names it.

SAMPLING (`sample`): a seeded random share (`SAMPLE_RATE`) of the carried cases of every validation runs uncarried, the
seed the validation's own (its head), so a replay draws the same cases. An uncarried result that disagrees with the
carryable result at the same key is a KEY DEFECT (`key_defects`), which the sampling and the nightly-read step report.
"""
from __future__ import annotations

import dataclasses
import datetime as dt
import enum
import hashlib
import json
import locale
import os
import pathlib
import platform
import re
import sys
from collections.abc import Callable, Iterable, Mapping, Sequence

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
if str(REPO / "scripts") not in sys.path:
    sys.path.append(str(REPO / "scripts"))

KEY_SCHEMA = "pipeline-key 1"
OBSERVATION_SCHEMA = 1

#: THE KEY CODE: every file whose content decides what a key is. A change to one changes every key, so a subject that
#: changes the key code runs uncarried (DESIGN-pipeline.md 5.2 "Carry", 5.11). It is closed under import: every module a
#: key-code module imports is key code or is in NOT_KEY_CODE with the reason it decides no key (the drift test,
#: scripts/selftests/pipeline/keys/test_keys.py, case_h).
KEY_CODE = ("scripts/pipeline/keys.py", "scripts/pipeline/impact.py", "scripts/buildgraph.py",
            "scripts/gate_differential.py", "scripts/build_targets.json",
            # what a target reads: the classification's matcher, the static reads of a script and of C# source
            "scripts/lane_classification.py", "scripts/source_reads.py", "scripts/csharp_lexer.py",
            "scripts/csharp_modifiers.py", "scripts/selftest_layout.py", "scripts/live_tools.py",
            # what a self-test reads: the trace, the clock shim every traced process starts with
            "scripts/self_test_inputs.py", "scripts/self_test_clock.py",
            # the door every git read of a key passes through
            "scripts/pipeline/git.py")

#: The modules a key-code module imports that decide no key, each with why. Every other import of a key-code module is
#: key code (`KEY_CODE`).
NOT_KEY_CODE = {
    "scripts/standard_streams.py": "the standard streams' encoding of an entry point",
    "scripts/scratch_repo.py": "the scratch repositories of a module's own self-test",
    "scripts/detached.py": "the opener the store appends an observation through: where a result is kept, not its key",
    "scripts/sharedfile.py": "the atomic rewrite of the store's case index: where a result is kept, not its key",
    "scripts/pipeline/capacity.py": "the git common directory the store lives in: where a result is kept, not its key",
    "scripts/test_population.py": "the verdicts read from a trx and the scrub rule a declaration is checked against: "
                                  "what is recorded at a key and what is refused, never a part of one",
    "scripts/gate_verdict.py": "the name of the preflight's trx, whose verdicts are recorded at a key",
    "scripts/gate_host.py": "the host's facets for the `status` report; the gate hands a key its facets as values, so "
                            "a change to what a facet reads changes the key through the value",
    "scripts/self_tests.py": "the runner, in every self-test's key itself (self_test_inputs.RUNNER); elsewhere read by "
                             "the inert lane's audit of code readers and by the trace's own command line",
}

#: The share of the carried cases a validation runs uncarried (DESIGN-pipeline.md 5.2 "The nets"; section 11 measures
#: the rate that finds a seeded key defect within one day).
SAMPLE_RATE = 0.02

#: The store, in the git common directory every checkout of the repository shares.
STORE_DIR = "cobol-pipeline-keys"

#: How many distinct keys of one traced case the index keeps (`Store.history`): the newest, so a branch that reverts a
#: change finds the key it had before it.
HISTORY_KEEP = 20

#: THE TARGET RECORDS' FAMILY (`target_key`), and how many keys of one target the index keeps: a target's key moves with
#: every change to its inputs, so it keeps more than a traced case; a key past it costs that target one run, never a
#: wrong carry. The store ref prunes by age besides (`store_ref.PRUNE_DAYS`).
TARGET_FAMILY = "target"
TARGET_KEEP = 200

#: AN OBSERVATION FILE NOT WRITTEN FOR THIS LONG is pruned (`Store.prune`): a key no tree has any more (a compiler change
#: gives thousands of carried cases new keys at once). The prune runs at most once a day (PRUNE_MARK), from the writer
#: that records the most (`gate_differential.Differ.record`); a key pruned costs its case one run, never a wrong carry.
PRUNE_DAYS = 21
PRUNE_MARK = "pruned"

#: The environment variables a case's run reads, by prefix (DESIGN-test-build-ci.md 3.14.13 "What the run reads").
ENV_PREFIXES = ("WISEOWL_COBOL_",)
#: THE PLUMBING VARIABLES, each with why it is no part of what a case's run reads: they name the process tree a run
#: belongs to or a file of the run, so they differ from one gate to the next on the same host. Held in the ENVIRONMENT
#: part, they would give every self-test and audit a new key each gate, and nothing would carry between gates.
NOT_ENVIRONMENT = {
    "WISEOWL_COBOL_LEASE": "the id of the worktree lease the gate holds (worktree_lease.PRESENT_ENV): new each gate",
    "WISEOWL_COBOL_GOVERNED": "the name of the governed job the run's processes are in (capacity.GOVERNED_ENV)",
    "WISEOWL_COBOL_CHILD_WAIT_LEDGER": "the supervisor's child-slot wait ledger, a file of the run (capacity.CHILD_LEDGER_ENV)",
    "WISEOWL_COBOL_CHILD_SLOT_DIR": "where a process takes its child slots (capacity.CHILD_DIR_ENV): the budget, not a result",
    "WISEOWL_COBOL_SCRATCH_LOCKS_ONLY": "the self-test lock guard (worktree_lease.SCRATCH_ONLY_ENV): where locks may lie",
    "WISEOWL_COBOL_HARNESS_LOG": "the test harness's observation log, a file of the run (gate_host.host_env)",
    "WISEOWL_COBOL_TRACKED_FILES": "the run's tracked-file list, a file of the run (gate_host.TRACKED_FILES): its content "
                                   "is the tree, which the key holds",
}

_DEFECT = re.compile(r"PB\d+")


class Part(enum.Enum):
    FLOOR = "floor"
    FACETS = "facets"
    ENVIRONMENT = "environment"
    HARNESS = "harness"
    EXPECTED = "expected"
    GIT = "git"
    OWN = "own"
    KEY_CODE = "key-code"


class Outcome(enum.Enum):
    PASS = "PASS"
    RED = "RED"
    UNJUDGED = "UNJUDGED"
    NAMED = "NAMED"


class KeyRefused(ValueError):
    """A key that cannot be made as asked: a part missing, a family with no declaration."""


@dataclasses.dataclass(frozen=True)
class Declaration:
    """A FAMILY's narrowing below its floor: the parts its key holds in place of FLOOR, the drift test that holds the
    declaration to what the family's cases read, and the design section that states it."""
    family: str
    requires: frozenset[Part]
    drift_test: str
    section: str


#: THE FAMILIES THAT MAY NARROW. A family not named here is keyed at its floor; a case of no family with a floor is not
#: keyed at all and runs.
DECLARATIONS: dict[str, Declaration] = {
    d.family: d for d in (
        Declaration("conformance-carried", frozenset({Part.FACETS, Part.HARNESS, Part.EXPECTED, Part.OWN}),
                    "the BUILD TARGETS audit (buildgraph.load_targets, buildgraph._differential)",
                    "DESIGN-test-build-ci.md 3.14.13"),
        Declaration("conformance-capture", frozenset({Part.FACETS, Part.OWN}),
                    "the BUILD TARGETS audit (buildgraph._differential: a `program` input is never code the test host "
                    "compiles in) and the capture arms of scripts/selftests/gate/test_differential.py",
                    "DESIGN-test-build-ci.md 3.14.13"),
        Declaration("selftest", frozenset({Part.FACETS, Part.OWN}),
                    "self_tests.py's self-test (fleet_arms) and self_test_inputs.py's",
                    "DESIGN-test-build-ci.md 3.14.10"),
        Declaration("audit", frozenset({Part.FACETS, Part.OWN}),
                    "self_test_inputs.py's self-test (the tracer) and the gate's audit-carry arms "
                    "(scripts/selftests/gate/test_audit_carry.py)",
                    "DESIGN-pipeline.md 5.2"),
    )
}


def _digest(*chunks: bytes) -> str:
    h = hashlib.sha256()
    for c in chunks:
        h.update(c + b"\0")
    return h.hexdigest()


def canonical(value: object) -> bytes:
    """The one byte form a part's value is digested in: sorted keys, no spaces, UTF-8."""
    return json.dumps(value, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode("utf-8")


def canonical_digest(value: object) -> str:
    """A part's digest from a value (the facets of a narrowed key, for one): the digest of its `canonical` form."""
    return _digest(canonical(value))


@dataclasses.dataclass(frozen=True)
class Key:
    """ONE CASE'S KEY: the case, its family, whether it is at the floor, and its parts. `digest` is what the store files
    the case's observations under; two cases never share a key (the case is in it)."""
    case: str
    family: str
    narrowed: bool
    parts: tuple[tuple[str, str], ...]

    @property
    def digest(self) -> str:
        return _digest(KEY_SCHEMA.encode(), self.case.encode("utf-8"), self.family.encode("utf-8"),
                       b"narrowed" if self.narrowed else b"floor", canonical(dict(self.parts)))

    def part(self, part: Part) -> str | None:
        return dict(self.parts).get(part.value)


def target_key(target: str, floor: str) -> Key:
    """THE KEY OF A TARGET RECORD (module docstring): the target at its floor alone, `floor` being `buildgraph.key`'s
    digest (or a test fixture's name for one). The one maker of a `Key` beside the `Keyer`."""
    if not re.fullmatch(r"[\w.-]+", target):
        raise KeyRefused(f"not a target name: {target!r}")
    if not floor:
        raise KeyRefused(f"{target}: a target record's key is its floor, and it is empty")
    return Key(target, TARGET_FAMILY, False, ((Part.FLOOR.value, floor),))


def is_pass(rec: object, target: str, floor: str) -> bool:
    """THE ONE ACCEPTANCE RULE of a target record, wherever it was read (this host's store or the store ref): a pass of
    exactly this target at exactly this floor."""
    return (isinstance(rec, Mapping) and rec.get("result") == "pass" and rec.get("key") == floor
            and rec.get("target") == target)


def key_code_digest(blob_of: Callable[[str], str | None]) -> str:
    """The KEY_CODE part: the blob id of each key-code file at the tree being validated (`-` for one it lacks)."""
    return _digest(*(f"{p}\t{blob_of(p) or '-'}".encode("utf-8") for p in KEY_CODE))


def environment(dotnet: str, env: Mapping[str, str] | None = None) -> str:
    """The ENVIRONMENT part of this host: the OS build, `dotnet` (the .NET runtime and SDK builds, as the caller read
    them: `host_dotnet`), the culture and every `WISEOWL_COBOL_*` variable but the plumbing (`NOT_ENVIRONMENT`). Not the
    working directory: every checkout of the repository runs its cases from its own root over the same tracked content,
    and a train's tree carries its member's validation from another worktree (DESIGN-pipeline.md 5.2)."""
    env = os.environ if env is None else env
    values = {"os": platform.platform(), "dotnet": dotnet, "culture": locale.setlocale(locale.LC_CTYPE),
              "vars": {k: v for k, v in env.items() if k.startswith(ENV_PREFIXES) and k not in NOT_ENVIRONMENT}}
    return _digest(canonical(values))


_HOST_ENVIRONMENT: list[str] = []


def host_environment() -> str:
    """THIS HOST'S ENVIRONMENT part (`environment` over `host_dotnet`), read once per process: it starts `dotnet`
    twice. Every validation of this process keys with it."""
    if not _HOST_ENVIRONMENT:
        _HOST_ENVIRONMENT.append(environment(host_dotnet()))
    return _HOST_ENVIRONMENT[0]


def host_dotnet() -> str:
    """The .NET runtime and SDK builds of this host, the `dotnet` of `environment`: `dotnet --list-runtimes` and
    `dotnet --version` as they print, or `none` for a host with no `dotnet` on its PATH."""
    import subprocess  # noqa: PLC0415
    try:
        runtimes = subprocess.run(["dotnet", "--list-runtimes"], capture_output=True, text=True, check=True).stdout
        sdk = subprocess.run(["dotnet", "--version"], capture_output=True, text=True, check=True).stdout
    except (OSError, subprocess.CalledProcessError):
        return "none"
    return f"{sdk.strip()}\n{runtimes.strip()}"


@dataclasses.dataclass(frozen=True)
class Keyer:
    """Makes the keys of one validation: one tree's KEY_CODE digest, one host's ENVIRONMENT, and the suspended families
    (`Suspensions.suspended`). Every key it makes holds both; no other constructor of a `Key` is used by the pipeline."""
    key_code: str
    environment: str
    suspended: frozenset[str] = frozenset()

    def _key(self, case: str, family: str, narrowed: bool, parts: Mapping[Part, str]) -> Key:
        if empty := sorted(p.value for p, v in parts.items() if not v):
            raise KeyRefused(f"{case}: the part(s) {', '.join(empty)} of its key are empty")
        full = {**{p.value: v for p, v in parts.items()},
                Part.ENVIRONMENT.value: self.environment, Part.KEY_CODE.value: self.key_code}
        return Key(case, family, narrowed, tuple(sorted(full.items())))

    def floor(self, case: str, family: str, floor: str) -> Key:
        """The case keyed at its target's floor (`buildgraph.key`)."""
        return self._key(case, family, False, {Part.FLOOR: floor})

    def narrowed(self, case: str, family: str, floor: str, parts: Mapping[Part, str]) -> Key:
        """The case keyed by its family's declaration, or AT THE FLOOR when the family is suspended by a key defect.
        KeyRefused for a family with no declaration, or parts other than the declaration's."""
        decl = DECLARATIONS.get(family)
        if decl is None:
            raise KeyRefused(f"{case}: the family {family!r} has no declaration (keys.DECLARATIONS), so it is keyed at "
                            "its floor")
        if family in self.suspended:
            return self.floor(case, family, floor)
        if set(parts) != decl.requires:
            raise KeyRefused(f"{case}: the family {family!r} declares the parts "
                            f"{', '.join(sorted(p.value for p in decl.requires))}; given "
                            f"{', '.join(sorted(p.value for p in parts))}")
        return self._key(case, family, True, parts)


# ── the store ───────────────────────────────────────────────────────────────────────────────────────────────────────


@dataclasses.dataclass(frozen=True)
class Observation:
    """One observation at a key: what the case did (`outcome`), when, at which head, in which run, whether it ran
    uncarried as a sample; a NAMED one is a kb/Work `defect` naming the red and UNJUDGED observations before it."""
    outcome: Outcome
    case: str
    at: str = ""
    head: str = ""
    run: str = ""
    sampled: bool = False
    defect: str = ""
    detail: Mapping[str, object] = dataclasses.field(default_factory=dict)

    def to_json(self) -> str:
        return json.dumps({"schema": OBSERVATION_SCHEMA, "outcome": self.outcome.value, "case": self.case,
                           "at": self.at, "head": self.head, "run": self.run, "sampled": self.sampled,
                           "defect": self.defect, "detail": dict(self.detail)}, sort_keys=True, ensure_ascii=False)

    @classmethod
    def from_json(cls, line: str) -> "Observation | None":
        """The observation a store line holds; None for a line of another schema or shape (it is no observation)."""
        try:
            d = json.loads(line)
            if d.get("schema") != OBSERVATION_SCHEMA:
                return None
            detail = d.get("detail", {})
            if not isinstance(detail, dict):
                return None
            return cls(Outcome(d["outcome"]), str(d["case"]), str(d.get("at", "")), str(d.get("head", "")),
                       str(d.get("run", "")), bool(d.get("sampled", False)), str(d.get("defect", "")), detail)
        except (ValueError, KeyError, TypeError, AttributeError):
            return None


@dataclasses.dataclass(frozen=True)
class Carry:
    """The carry rule's answer at one key: whether it carries, and why (the line a validation prints for the case)."""
    carries: bool
    why: str


#: The carry rule's reason for a key no validation observed (`carry`): a new case, or one whose reads changed.
NO_OBSERVATION = "no observation at its key"


def carry(observations: Sequence[Observation]) -> Carry:
    """THE CARRY RULE (module docstring): a PASS, and every RED or UNJUDGED observation named by a later NAMED one."""
    if not observations:
        return Carry(False, NO_OBSERVATION)
    unnamed: list[Observation] = []
    passed = False
    for o in observations:
        if o.outcome in (Outcome.RED, Outcome.UNJUDGED):
            unnamed.append(o)
        elif o.outcome is Outcome.NAMED:
            unnamed.clear()
        elif o.outcome is Outcome.PASS:
            passed = True
    if unnamed:
        first = unnamed[0]
        return Carry(False, f"{len(unnamed)} {first.outcome.value} observation(s) at its key "
                            f"(first {first.at or '?'} in run {first.run or '?'}) and no kb/Work defect names them")
    if not passed:
        return Carry(False, "no PASS at its key")
    return Carry(True, "a PASS at its key and no unnamed red")


class Store:
    """THE PER-OBSERVATION STORE (module docstring)."""

    def __init__(self, directory: pathlib.Path):
        self.dir = pathlib.Path(directory)

    @classmethod
    def for_repo(cls, repo: pathlib.Path) -> "Store":
        from pipeline.capacity import git_common_dir  # noqa: PLC0415  (this directory's, by the scripts/ path)
        return cls(git_common_dir(repo) / STORE_DIR)

    def path(self, digest: str) -> pathlib.Path:
        if not re.fullmatch(r"[0-9a-f]{64}", digest):
            raise ValueError(f"{digest!r} is no key digest")
        return self.dir / digest[:2] / f"{digest}.jsonl"

    def observations(self, key: Key) -> list[Observation]:
        """Every observation at the key, in the order written; a line of another case or shape is skipped."""
        return self.at(key.digest, key.case)

    def at(self, digest: str, case: str) -> list[Observation]:
        """Every observation of `case` filed at the key digest `digest` (`observations`, for a digest `history` gave)."""
        try:
            text = self.path(digest).read_text(encoding="utf-8")
        except FileNotFoundError:
            return []
        found = (Observation.from_json(line) for line in text.splitlines() if line.strip())
        return [o for o in found if o is not None and o.case == case]

    def _index(self, family: str, case: str) -> pathlib.Path:
        h = _digest(family.encode("utf-8"), case.encode("utf-8"))
        return self.dir / "cases" / h[:2] / f"{h}.jsonl"

    def history(self, family: str, case: str, keep: int = HISTORY_KEEP) -> list[str]:
        """The key digests a TRACED case of `family` was recorded at (`record(..., index=True)`), newest first, at most
        `keep`."""
        try:
            text = self._index(family, case).read_text(encoding="utf-8")
        except FileNotFoundError:
            return []
        out: list[str] = []
        for line in reversed(text.splitlines()):
            digest = line.strip()
            if re.fullmatch(r"[0-9a-f]{64}", digest) and digest not in out:
                out.append(digest)
        return out[:keep]

    def record(self, key: Key, observation: Observation, index: bool = False, keep: int = HISTORY_KEEP) -> None:
        """Append one observation at the key (one write of one whole line). `index`: the case is of a traced family, so
        its key is also appended to the case's index (`history`), and the keys past its newest `keep` are removed with
        their observations."""
        from detached import open_shared_text  # noqa: PLC0415  (scripts/: THE one opener of a shared file)
        if observation.case != key.case:
            raise ValueError(f"an observation of {observation.case} recorded at the key of {key.case}")
        if observation.outcome is Outcome.NAMED and not _DEFECT.fullmatch(observation.defect):
            raise ValueError(f"a NAMED observation names a kb/Work defect, PB<n>; given {observation.defect!r}")
        if not observation.at:
            observation = dataclasses.replace(observation, at=_now())
        path = self.path(key.digest)
        path.parent.mkdir(parents=True, exist_ok=True)
        with open_shared_text(path) as fh:
            fh.write(observation.to_json() + "\n")
        if index:
            self._indexed(key, keep)

    def _indexed(self, key: Key, keep: int) -> None:
        """Append the key to its case's index; past `keep` distinct keys, rewrite the index to its newest and
        remove the dropped keys' files (another writer's append between the read and the rewrite can be lost from the
        index, which costs that case one run, never a wrong carry)."""
        import sharedfile  # noqa: PLC0415  (scripts/: a whole file replaced atomically)
        from detached import open_shared_text  # noqa: PLC0415
        index = self._index(key.family, key.case)
        index.parent.mkdir(parents=True, exist_ok=True)
        with open_shared_text(index) as fh:
            fh.write(key.digest + "\n")
        lines = [d.strip() for d in (sharedfile.read_text(index) or "").splitlines() if d.strip()]
        if len(lines) <= keep:
            return
        kept = self.history(key.family, key.case, keep)
        sharedfile.replace_text(index, "".join(f"{d}\n" for d in reversed(kept)))
        for d in set(lines) - set(kept):
            if re.fullmatch(r"[0-9a-f]{64}", d):
                sharedfile.remove(self.path(d), missing_ok=True)

    def name(self, key: Key, defect: str, head: str = "", run: str = "") -> None:
        """A kb/Work defect names the red and UNJUDGED observations at the key so far."""
        self.record(key, Observation(Outcome.NAMED, key.case, head=head, run=run, defect=defect))

    def carry(self, key: Key) -> Carry:
        return carry(self.observations(key))

    def prune(self, now: float | None = None, days: int = PRUNE_DAYS) -> int | None:
        """Remove every observation file not written for `days` before `now`, at most once a day (the PRUNE_MARK
        file's age); None when the last prune was within the day, else how many were removed. `now` is by default the
        FILE SYSTEM's clock (a probe file's stamp), the one that stamped the files, never this process's (a test's planted
        clock, a host whose clock differs from its share's). A file another writer appends to meanwhile is re-created by
        its append."""
        self.dir.mkdir(parents=True, exist_ok=True)
        if now is None:
            probe = self.dir / f".clock-{os.getpid()}"
            probe.write_text("", encoding="utf-8", newline="\n")
            try:
                now = probe.stat().st_mtime
            finally:
                probe.unlink(missing_ok=True)
        mark = self.dir / PRUNE_MARK
        try:
            if now - mark.stat().st_mtime < 86400:
                return None
        except FileNotFoundError:
            pass
        mark.write_text(_now() + "\n", encoding="utf-8", newline="\n")
        os.utime(mark, (now, now))
        cutoff, removed = now - days * 86400, 0
        for path in self.dir.glob("??/*.jsonl"):
            try:
                if path.stat().st_mtime < cutoff:
                    path.unlink()
                    removed += 1
            except OSError:
                pass   # another writer's or another prune's
        return removed

    def record_target(self, target: str, floor: str, rec: Mapping[str, object]) -> None:
        """Record what `target` proved at its floor (module docstring, A TARGET RECORD): the caller has proven it (a
        green host and an EXACT population, or a traced generation whose outputs are all declared)."""
        body = {**rec, "target": target, "key": floor, "result": "pass"}
        self.record(target_key(target, floor), Observation(Outcome.PASS, target, head=str(rec.get("head") or ""),
                                                           run=str(rec.get("run") or ""), detail=body),
                    index=True, keep=TARGET_KEEP)

    def target_record(self, target: str, floor: str) -> dict | None:
        """The newest record of `target` at `floor` that `is_pass` accepts, or None: THE ONE RULE of a target being up to
        date."""
        for o in reversed(self.observations(target_key(target, floor))):
            if o.outcome is Outcome.PASS and is_pass(o.detail, target, floor):
                return dict(o.detail)
        return None

    def target_records(self, targets: Iterable[str]) -> dict[tuple[str, str], dict]:
        """Every record the store holds of each of `targets`, by (target, floor): what the store ref publishes."""
        out: dict[tuple[str, str], dict] = {}
        for target in targets:
            for digest in self.history(TARGET_FAMILY, target, TARGET_KEEP):
                for o in reversed(self.at(digest, target)):
                    floor = str(o.detail.get("key") or "")
                    if (o.outcome is Outcome.PASS and is_pass(o.detail, target, floor)
                            and target_key(target, floor).digest == digest):
                        out.setdefault((target, floor), dict(o.detail))
                        break
        return out


def _now() -> str:
    return dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds")


# ── suspensions: a family a KEY DEFECT stopped narrowing ────────────────────────────────────────────────────────────


@dataclasses.dataclass(frozen=True)
class Suspensions:
    """`<store>/suspended.jsonl`: one line per SUSPEND (a family, the key defect's note) or RESUME (the same note, when
    its fix landed). A family is suspended while a SUSPEND of it has no RESUME naming the same defect."""
    store: Store

    @property
    def path(self) -> pathlib.Path:
        return self.store.dir / "suspended.jsonl"

    def _lines(self) -> list[dict]:
        try:
            text = self.path.read_text(encoding="utf-8")
        except FileNotFoundError:
            return []
        out = []
        for line in text.splitlines():
            try:
                d = json.loads(line)
            except ValueError:
                continue
            if isinstance(d, dict) and d.get("event") in ("suspend", "resume"):
                out.append(d)
        return out

    def suspended(self) -> dict[str, tuple[str, ...]]:
        """Each suspended family and the defects that hold it."""
        held: dict[str, list[str]] = {}
        for d in self._lines():
            fam, defect = str(d.get("family")), str(d.get("defect"))
            if d["event"] == "suspend":
                held.setdefault(fam, []).append(defect)
            elif defect in held.get(fam, []):
                held[fam].remove(defect)
        return {f: tuple(ds) for f, ds in held.items() if ds}

    def _write(self, event: str, family: str, defect: str, why: str) -> None:
        from detached import open_shared_text  # noqa: PLC0415
        if not _DEFECT.fullmatch(defect):
            raise ValueError(f"a {event} names a kb/Work defect, PB<n>; given {defect!r}")
        self.path.parent.mkdir(parents=True, exist_ok=True)
        with open_shared_text(self.path) as fh:
            fh.write(json.dumps({"event": event, "family": family, "defect": defect, "why": why, "at": _now()},
                                sort_keys=True) + "\n")

    def suspend(self, family: str, defect: str, why: str) -> None:
        self._write("suspend", family, defect, why)

    def resume(self, family: str, defect: str, why: str) -> None:
        self._write("resume", family, defect, why)


# ── a validation's decisions ────────────────────────────────────────────────────────────────────────────────────────


@dataclasses.dataclass(frozen=True)
class Decision:
    """Whether a case runs, and why; a carried case drawn by the sampling runs uncarried (`sampled`)."""
    case: str
    runs: bool
    why: str
    sampled: bool = False


def sample(carried: Iterable[str], seed: str, rate: float = SAMPLE_RATE) -> frozenset[str]:
    """The carried cases this validation runs uncarried: each case whose digest with the seed falls under `rate`, so
    the draw is the same for the same seed and independent per case."""
    if not 0 <= rate <= 1:
        raise ValueError(f"a sampling rate is a share of the carried cases, 0 to 1; given {rate}")
    bound = int(rate * (1 << 64))
    return frozenset(c for c in carried
                     if int.from_bytes(hashlib.sha256(f"{seed}\0{c}".encode("utf-8")).digest()[:8], "big") < bound)


def decide(cases: Mapping[str, Key | None], store: Store, seed: str, rate: float = SAMPLE_RATE) -> dict[str, Decision]:
    """EVERY CASE'S DECISION in one validation: a case with no key runs; a case whose key carries is carried, unless
    the sampling draws it; every other case runs, with the carry rule's reason."""
    out: dict[str, Decision] = {}
    carried: list[str] = []
    for case, key in cases.items():
        if key is None:
            out[case] = Decision(case, True, "no declared key")
            continue
        c = store.carry(key)
        if c.carries:
            carried.append(case)
            out[case] = Decision(case, False, c.why)
        else:
            out[case] = Decision(case, True, c.why)
    for case in sample(carried, seed, rate):
        out[case] = Decision(case, True, "carried, drawn by the sampling: runs uncarried", sampled=True)
    return out


@dataclasses.dataclass(frozen=True)
class KeyDefect:
    """A case whose uncarried result disagrees with the carryable result at the same key."""
    case: str
    family: str
    key: str
    narrowed: bool
    observed: Outcome
    head: str
    run: str


@dataclasses.dataclass(frozen=True)
class KeyDefects:
    """`<store>/key-defects.jsonl`: THE KEY-DEFECT JOURNAL. Each key defect a net found (`key_defects`: the sampling in
    a validation, the nightly's uncarried run) is one line, journaled the moment it is found; the key-defect step files
    its kb/Work defect and suspends its family (`Suspensions`) from here, so no defect a net saw waits on the net that
    saw it."""
    store: Store

    @property
    def path(self) -> pathlib.Path:
        return self.store.dir / "key-defects.jsonl"

    def add(self, defect: KeyDefect, net: str) -> None:
        from detached import open_shared_text  # noqa: PLC0415
        self.path.parent.mkdir(parents=True, exist_ok=True)
        with open_shared_text(self.path) as fh:
            fh.write(json.dumps({**dataclasses.asdict(defect), "observed": defect.observed.value, "net": net,
                                 "at": _now()}, sort_keys=True) + "\n")

    def entries(self) -> list[dict]:
        """Every journaled defect, oldest first; a line that is not one whole record is skipped (a writer killed mid-line)."""
        try:
            text = self.path.read_text(encoding="utf-8")
        except FileNotFoundError:
            return []
        out = []
        for line in text.splitlines():
            try:
                d = json.loads(line)
            except ValueError:
                continue
            if isinstance(d, dict) and {"case", "family", "key", "net"} <= d.keys():
                out.append(d)
        return out


def key_defects(uncarried: Iterable[tuple[Key, Observation]], store: Store) -> list[KeyDefect]:
    """Each uncarried observation (a sample's, the nightly's) that is RED where the store, before it, carries the key.
    An UNJUDGED observation judges nothing and names no defect; a PASS agrees with a carried PASS."""
    out = []
    for key, obs in uncarried:
        if obs.outcome is not Outcome.RED:
            continue
        before = [o for o in store.observations(key) if not (o.run == obs.run and o.run)]
        if carry(before).carries:
            out.append(KeyDefect(key.case, key.family, key.digest, key.narrowed, obs.outcome, obs.head, obs.run))
    return out


def self_check() -> list[str]:
    """The module's own rules over its tables: every declaration names its drift test and requires OWN or FACETS in
    place of the floor, and never FLOOR, ENVIRONMENT or KEY_CODE (the Keyer adds those)."""
    found = []
    for d in DECLARATIONS.values():
        if not d.drift_test or not d.section:
            found.append(f"{d.family}: a declaration names its drift test and its design section")
        if d.requires & {Part.FLOOR, Part.ENVIRONMENT, Part.KEY_CODE}:
            found.append(f"{d.family}: requires a part the Keyer adds or the floor it replaces")
        if Part.FACETS not in d.requires:
            found.append(f"{d.family}: a narrowed key has no floor, so it names its facets")
    return found
