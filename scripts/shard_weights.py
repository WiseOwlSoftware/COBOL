#!/usr/bin/env python3
"""shard_weights.py -- HOW EVENLY THE MERGE GROUP'S SHARDS DIVIDE THE TEST WORK (the
review's R7: "the weights file goes stale ... the nightly report at > 1.5x spread is the regeneration trigger").

    python scripts/shard_weights.py report                      # the newest merge-group runs of the last 24 hours, from GitHub
    python scripts/shard_weights.py report --from-dir DIR       # trx already downloaded: DIR/<run id>/<artifact>/*.trx
    python scripts/shard_weights.py --self-test

THE MEASURE. Every test job of build-and-test.yml uploads its trx as the artifact `test-results-<OS>-<job>`; that
artifact is one SHARD. A shard's wall time is the sum, over its trx files, of the test run's own `<Times start= finish=>`
(the `dotnet test` step's wall clock, not the sum of its tests: shards run their tests in parallel). The SPREAD of one
OS's shards in one run is the slowest shard's wall over the mean shard wall: 1.0 is a perfect division, and the merge
group's wall time is the slowest shard's. The day's verdict is the WORST spread of any OS in any run of the window:

    === SHARD SPREAD: 1.31x WITHIN (<= 1.50x) (run 123, Linux: slowest test-results-Linux-unit 410 s, mean 313 s over 4 shards; 3 run(s) in the last 24 h) ===

A spread above THRESHOLD is OVER: the division does not match the cost of the work (a class grows, a class is added)
and the weights file is regenerated; this command exits 1 so the nightly run is red, and it files nothing itself.

STALE. Beside the spread the line reports the worst UNWEIGHTED work of the measured (run, OS): the
seconds its shards spent in test classes the weights file does not name (each shard's trx read by `class_seconds`, the
reader `generate` keys the weights by) over the mean shard's class seconds, and the heaviest such class. The deal meets
those classes blind, at `default_seconds`, after every named class, so a heavy new class lands whole on one shard. Above
UNWEIGHTED_LIMIT the file is STALE and the command exits 1, naming the remedy. The share grows with each class a landing
adds, while the spread is shared runners' wall clock, so STALE reddens on the cause days before OVER does on the effect:

    === SHARD SPREAD: 1.22x WITHIN (<= 1.50x) (...; unweighted work 0.25 of a mean shard (> 0.10; run 123, Windows: 112 class(es) the weights file does not name, 253 s, the heaviest N.CommunicationCcvsTests 118 s): STALE, regenerate it (shard_weights.py generate)) ===

WHEN THE REPORT IS LIVE. OVER names the weights file as the remedy, so the report measures only while the merge group
shards by that file: `tests/_shared/test-weights.json` exists AND build-and-test.yml names `WISEOWL_COBOL_SHARD` (the
weighted-shard matrix). Without them the shards are the name split's, whose spread no regeneration can
change, so the live report is `NOT MEASURED` (exit 0) rather than a daily red nobody can act on. `--from-dir` always
measures: it is the tool for reading downloaded trx by hand.

THE COST. A run's `test-results-*` artifacts are about 200 MB unpacked (the trx are most of it) and a day holds dozens of
runs, so `report` never holds the window at once: it downloads ONE run at a time into a scratch directory, reads that
run's shard walls and deletes the directory before the next, and it reads at most MAX_RUNS shard runs, the newest of the
window. The verdict line says when the cap applied.

WHAT IS MEASURED, AND WHAT IS NOT. The spread is measured only over the population the weights deal.
tests/_shared/Gate/TestWeights.cs `TestWeights.Deal` balances the SUM over every assembly the weights file names, in one pass, not each
assembly alone. A Windows leg runs only the target assemblies with no published pass at the merged tree's
key, so its shards may run one assembly's share of a deal balanced over three, and that spread is the deal's design,
which no regeneration changes (a Unit share dealt alone can sit at 1.50x with every weight exact).
So the OS of a run whose shards together ran fewer than every assembly the weights file names is PARTIAL: it is left
out, and the verdict line names it. A window that read shard runs and measured no (run, OS), every one partial or of
one shard, is UNMEASURED (exit 2), however the assemblies were covered across runs, and so is a run whose
shard artifacts (`test-results-<OS>-shard-<k>`) hold no trx (a report that measured nothing is never a green). A weights file that names an assembly no shard of the window ran at all is
UNMEASURED (exit 2): the file deals load to an assembly that does not run, which a regeneration repairs, and a report
that called every run partial would never measure again. A shard's assemblies are the test assembly keys of the classes its
trx ran (`class_seconds`, the reader `generate` keys the weights by).

Only a merge-group run whose conclusion is `success` is read: a red run's shards were
cut short or retried, so their times are not the work's. A run with no shard artifact (an inert or a tooling change
skips the matrix; a self-test job's verdict file is no shard) is not a shard run and is not counted. A window with no shard run is `NOT MEASURED` and exits 0: nothing
landed, so nothing divided. A run whose artifacts cannot be read or downloaded is `UNMEASURED` and exits 2: a report that
cannot see is never a green. Artifacts live 14 days (.github/actions/upload-results), so `--hours` beyond 336 reads nothing.

THE WEIGHTS FILE (`generate`). `tests/_shared/test-weights.json` gives every test class the seconds it
costs a merge-group run: per (run, OS), the sum over every trx of that run's artifacts of the durations of the class's
results (INV-1's re-run of the NIST classes on Linux included: it runs in the same shard as its class), and per class the
MEDIAN of those observations. A class's assembly is its trx definition's `codeBase`, keyed as the test framework keys it
(`WiseOwl.Cobol.Tests.<key>.dll` -> `<key>`). `default_seconds`, the median class weight, is the weight of a class the
file does not name (one added since). GateTestFramework (tests/_shared/Gate/GateShard.cs) reads the file, embedded
in every test assembly, and deals the classes to the shards of `WISEOWL_COBOL_SHARD=k/N` longest first; a stale weight
costs balance, never coverage, because every discovered class gets exactly one shard and `ci-gate` checks the names
(test_population.py check). The file changes only when someone regenerates it, which the nightly's OVER asks for:

    python scripts/shard_weights.py generate                    # the newest GENERATE_RUNS successful merge-group runs
    python scripts/shard_weights.py generate --from-dir DIR     # trx already downloaded: DIR/<run id>/<artifact>/*.trx
"""
from __future__ import annotations

import argparse
import datetime
import fnmatch
import json
import re
import statistics
import subprocess
import sys
import tempfile
from pathlib import Path
from types import MappingProxyType
from typing import Callable, Mapping, NamedTuple, TypeVar

import one_leg_families
from one_leg_families import Family
from standard_streams import ensure_utf8  # (scripts/, this file's own directory)
from test_population import UnreadableTrx, trx_root  # THE one trx reader, which names a file it cannot read

#: The spread above which the division is OVER (PIPELINE-REVIEW section 3.1: "above 1.5 times is a kb/Work note").
THRESHOLD = 1.5
#: The UNWEIGHTED work above which the weights file is STALE: the seconds one OS's shards of one run
#: spent in test classes the file does not name, over the mean shard's class seconds. The deal gives each such class
#: `default_seconds` whatever it costs and deals them after every named class, so this is the most the deal's
#: blindness can add to one shard, as a share of a shard. At 0.10 the file is regenerated before that blindness alone
#: can move the spread by a tenth (an unweighted 92 s class dealt at 0.1 s is enough).
UNWEIGHTED_LIMIT = 0.10

#: The artifact prefix every test job's results carry: `test-results-<OS>-<job>`.
ARTIFACT_PREFIX = "test-results-"
#: A test SHARD's artifact (`test-results-<OS>-shard-<k>`, the pattern ci-gate downloads): the self-test jobs upload
#: their verdict files under ARTIFACT_PREFIX too (scripts/self_tests.py, THE VERDICT FILE), and those hold no trx.
SHARD_ARTIFACTS = ARTIFACT_PREFIX + "*-shard-*"

#: The window the nightly reads, and the workflow and event whose runs are the shards.
DEFAULT_HOURS = 24
#: The most shard runs one report reads (the newest of the window): each costs a download of about 200 MB and a parse of
#: its trx, so the nightly's 15 minutes bound it, not the day's landing count.
MAX_RUNS = 8
WORKFLOW = "build-and-test.yml"
EVENT = "merge_group"

#: The namespace of a Visual Studio test result (trx) file.
_TRX_NS = "{http://microsoft.com/schemas/VisualStudio/TeamTest/2010}"

#: The repository root (this file is scripts/shard_weights.py), the weights file and the workflow whose matrix consumes it.
REPO_ROOT = Path(__file__).resolve().parent.parent
WEIGHTS_FILE = "tests/_shared/test-weights.json"
WORKFLOW_FILE = ".github/workflows/" + WORKFLOW
SHARD_ENV = "WISEOWL_COBOL_SHARD"

#: The weights file's schema (tests/_shared/Gate/TestWeights.cs `TestWeights.Schema` reads exactly this one).
WEIGHTS_SCHEMA = 1
#: How many successful merge-group runs `generate` reads (the newest that ran the matrix), and the window it looks in:
#: the artifacts' whole life (.github/actions/upload-results keeps them 14 days).
GENERATE_RUNS = 3
GENERATE_HOURS = 336

#: The test assemblies are `WiseOwl.Cobol.Tests.<key>.dll`; the weights file and the shard hook name each by its key
#: (tests/_shared/Gate/TestWeights.cs `TestWeights.AssemblyKey` strips the same prefix).
TEST_ASSEMBLY = re.compile(r"(?:^|[/\\])WiseOwl\.Cobol\.Tests\.(?P<key>[^/\\]+)\.dll$", re.IGNORECASE)
#: A trx duration, `[d.]hh:mm:ss[.fffffff]`.
_DURATION = re.compile(r"^(?:(?P<d>\d+)\.)?(?P<h>\d+):(?P<m>\d+):(?P<s>\d+(?:\.\d+)?)$")

#: A `gh` call: arguments in, standard output out; a non-zero exit raises `GhError`.
Gh = Callable[[list[str]], str]
#: What one downloaded run reduces to (`shard_walls` for the report, `run_class_seconds` for the weights).
T = TypeVar("T")


class GhError(RuntimeError):
    """`gh` failed: the shards could not be listed or downloaded, so the day is UNMEASURED."""


def trx_times(trx: Path) -> float:
    """The wall seconds of one trx's test run: its `<Times>` finish minus start. Raises UnreadableTrx (naming the file)
    for a file that is not a trx, and ValueError for a trx with no `<Times>`: a shard with an unreadable trx is
    UNMEASURED, never zero."""
    root = trx_root(trx)
    times = root.find(f"{_TRX_NS}Times")
    if times is None or not times.get("start") or not times.get("finish"):
        raise ValueError(f"{trx}: no <Times start= finish=> element")
    start, finish = (datetime.datetime.fromisoformat(times.get(k)) for k in ("start", "finish"))
    return (finish - start).total_seconds()


class Shard(NamedTuple):
    """One shard of one run: the sum of its trx files' wall seconds, the test assemblies they ran, and the seconds of
    each (assembly, class) they ran (`class_seconds`, the one reader `generate` keys its weights by, so the report and
    the weights name a class alike). The trx of an assembly the deal gave the shard no class of has no result and
    names no assembly."""
    wall: float
    assemblies: frozenset[str]
    seconds: Mapping[tuple[str, str], float] = MappingProxyType({})


def shard_walls(run_dir: Path) -> dict[str, Shard]:
    """One run's shards: artifact directory name -> its wall, assemblies and class seconds. A `test-results-*` directory
    holding no trx (an upload that carried only logs) is left out, since it has no time to divide."""
    walls: dict[str, Shard] = {}
    for artifact in sorted(p for p in run_dir.iterdir() if p.is_dir() and p.name.startswith(ARTIFACT_PREFIX)):
        trxs = sorted(artifact.rglob("*.trx"))
        if trxs:
            seconds: dict[tuple[str, str], float] = {}
            for trx in trxs:
                for key, value in class_seconds(trx).items():
                    seconds[key] = seconds.get(key, 0.0) + value
            walls[artifact.name] = Shard(sum(trx_times(t) for t in trxs), frozenset(a for a, _ in seconds),
                                         MappingProxyType(seconds))
    return walls


def os_of(shard: str) -> str:
    """The OS of an artifact name `test-results-<OS>-<job>`."""
    return shard.removeprefix(ARTIFACT_PREFIX).split("-", 1)[0]


class Weights(NamedTuple):
    """What a weights file deals: the assemblies it names (the population a spread is measured over) and the (assembly,
    class) pairs it weighs; the deal meets every other class blind, at `default_seconds`. `families` are the one-leg
    families (tests/_shared/one-leg-families.json): a class of one runs on its leg only, so it is no work
    of the other leg's shards and its weight is its own leg's observations."""
    assemblies: frozenset[str]
    classes: frozenset[tuple[str, str]]
    families: tuple[Family, ...]


class Unweighted(NamedTuple):
    """The work of one (run, OS) the deal was blind to: `share` is the seconds of the classes the weights file does not
    name over the mean shard's class seconds; `classes` and `seconds` their count and sum; `heaviest` the costliest."""
    share: float
    classes: int
    seconds: float
    heaviest: tuple[str, float] | None


def unweighted(shards: Mapping[str, Shard], weighed: frozenset[tuple[str, str]],
               off_leg: Callable[[tuple[str, str]], bool]) -> Unweighted:
    """The work `shards` (one OS of one run) spent in classes `weighed` does not name, over the mean shard's class
    seconds (UNWEIGHTED_LIMIT). Shards with no class seconds have no work to weigh: share 0. A class
    `off_leg` names (a one-leg family of the other leg) is no work of this OS and counts nowhere."""
    blind: dict[tuple[str, str], float] = {}
    total = 0.0
    for shard in shards.values():
        for key, value in shard.seconds.items():
            if off_leg(key):
                continue
            total += value
            if key not in weighed:
                blind[key] = blind.get(key, 0.0) + value
    heaviest = max(blind.items(), key=lambda e: (e[1], e[0]), default=None)
    seconds = sum(blind.values())
    return Unweighted(seconds / (total / len(shards)) if total > 0 else 0.0, len(blind), seconds,
                      (heaviest[0][1], heaviest[1]) if heaviest else None)


def spreads(walls: dict[str, Shard], weights: Weights) -> tuple[list[tuple[float, str, str, float, int, Unweighted]], list[str]]:
    """Per OS with at least two shards that together ran every assembly `weights` deals: (slowest wall / mean wall, OS,
    slowest shard, mean wall, shard count, the work the deal was blind to); and each OS left out as PARTIAL, spelled
    `<OS> ran <assemblies>`. One shard cannot be unevenly divided, so an OS with one has no spread; an OS that ran a
    subset of the dealt assemblies ran a share of a deal balanced over all of them, whose spread no regeneration
    changes."""
    dealt = weights.assemblies
    grouped: dict[str, dict[str, Shard]] = {}
    for name, shard in walls.items():
        grouped.setdefault(os_of(name), {})[name] = shard
    found, partial = [], []
    for os_name, shards in sorted(grouped.items()):
        if len(shards) < 2:
            continue
        ran = frozenset().union(*(s.assemblies for s in shards.values()))
        if not dealt <= ran:
            partial.append(f"{os_name} ran {'+'.join(sorted(ran)) or 'no test'}")
            continue
        mean = sum(s.wall for s in shards.values()) / len(shards)
        slowest = max(shards, key=lambda k: shards[k].wall)
        found.append((shards[slowest].wall / mean if mean > 0 else 1.0, os_name, slowest, mean, len(shards),
                      unweighted(shards, weights.classes,
                                 lambda key, leg=os_name: one_leg_families.off_leg(list(weights.families), key[0], key[1], leg))))
    return found, partial


def verdict(runs: dict[str, dict[str, Shard]], hours: int, weights: Weights, threshold: float = THRESHOLD,
            cap: int | None = None, unweighted_limit: float = UNWEIGHTED_LIMIT) -> tuple[str, int]:
    """The verdict line and exit code for `runs` (run id -> shards) over the population `weights` deals.
    The worst spread of any OS of any run that ran every dealt assembly decides; an OS that ran a subset is PARTIAL,
    left out and named in the line. The worst UNWEIGHTED work of the measured (run, OS) is reported beside it, and above
    `unweighted_limit` the weights file is STALE (exit 1): the population has outgrown it, which
    `generate` repairs, and the report says so before the spread crosses the threshold on that blindness. No run is NOT
    MEASURED (exit 0); runs of which no (run, OS) was measured (every one partial or of one shard) are UNMEASURED
    (exit 2): a report that read shards and measured nothing is never a green. `cap` is MAX_RUNS when it limited the
    read: the line then says the newest `cap` runs were read, not the whole window. Raises ValueError when a dealt
    assembly ran in no shard of the window: the weights file deals load to an assembly that does not run, and every
    run would otherwise be partial forever."""
    dealt = weights.assemblies
    window = (f"in the last {hours} h" if cap is None or len(runs) < cap
              else f"(the newest {cap} of the last {hours} h)")
    ran_anywhere = frozenset().union(*(s.assemblies for walls in runs.values() for s in walls.values()))
    if runs and not dealt <= ran_anywhere:
        raise ValueError(f"{WEIGHTS_FILE} deals {', '.join(sorted(dealt - ran_anywhere))}, which no shard of the "
                         f"{len(runs)} run(s) {window} ran: regenerate it (shard_weights.py generate)")
    candidates, partial = [], []
    for rid, walls in runs.items():
        found, left_out = spreads(walls, weights)
        candidates += [(s, rid, rest) for s, *rest in found]
        partial += [f"run {rid} {p}" for p in left_out]
    partial_note = (f"; {len(partial)} partial (run, OS) left out, a subset of the dealt {'+'.join(sorted(dealt))}: "
                    + ", ".join(partial)) if partial else ""
    if not runs:
        return (f"=== SHARD SPREAD: NOT MEASURED -- no merge-group run ran the matrix {window} "
                "(an inert day divides nothing) ===", 0)
    if not candidates:
        # Shard runs were read and none measured: every (run, OS) was partial or had one shard. A report that read
        # shards and measured nothing fails loudly, however the assemblies were covered.
        return (f"=== SHARD SPREAD: UNMEASURED -- {len(runs)} shard run(s) {window}, and no (run, OS) with two or more "
                f"shards ran every dealt assembly, so no spread was measured{partial_note} ===", 2)
    worst, run_id, (os_name, slowest, mean, count, _) = max(candidates, key=lambda c: c[0])
    state = "OVER" if worst > threshold else "WITHIN"
    cmp = ">" if worst > threshold else "<="
    _, blind_run, (blind_os, *_, gap) = max(candidates, key=lambda c: c[2][-1].share)
    stale = gap.share > unweighted_limit
    heaviest = f", the heaviest {gap.heaviest[0]} {gap.heaviest[1]:.0f} s" if gap.heaviest else ""
    stale_note = (f"; unweighted work {gap.share:.2f} of a mean shard ({'>' if stale else '<='} {unweighted_limit:.2f}; "
                  f"run {blind_run}, {blind_os}: {gap.classes} class(es) the weights file does not name, "
                  f"{gap.seconds:.0f} s{heaviest})" + (": STALE, regenerate it (shard_weights.py generate)" if stale else ""))
    return (f"=== SHARD SPREAD: {worst:.2f}x {state} ({cmp} {threshold:.2f}x) (run {run_id}, {os_name}: slowest {slowest} "
            f"{runs[run_id][slowest].wall:.0f} s, mean {mean:.0f} s over {count} shards; {len(runs)} run(s) {window}"
            f"{stale_note}{partial_note}) ===", 1 if worst > threshold or stale else 0)


def read_weights(repo: Path = REPO_ROOT) -> Weights:
    """What the weights file deals: its `assemblies` keys (the population a shard spread is measured over) and the
    (assembly, class) pairs it weighs. Raises OSError or ValueError for a file that cannot be read, names no assembly or
    holds an assembly that is not an object: a report with no population is UNMEASURED, never a spread over whatever
    ran."""
    path = repo / WEIGHTS_FILE
    assemblies = json.loads(path.read_text(encoding="utf-8")).get("assemblies")
    if not isinstance(assemblies, dict) or not assemblies:
        raise ValueError(f"{path}: names no assembly to deal")
    if not all(isinstance(members, dict) for members in assemblies.values()):
        raise ValueError(f"{path}: an assembly's weights are not an object of class weights")
    families = tuple(one_leg_families.read(repo))   # after the weights: each is refused, never defaulted
    return Weights(frozenset(assemblies),
                   frozenset((assembly, cls) for assembly, members in assemblies.items() for cls in members), families)


def _gh(args: list[str]) -> str:
    try:
        done = subprocess.run(["gh", *args], capture_output=True, text=True, encoding="utf-8", check=False)
    except OSError as error:
        raise GhError(f"gh could not start: {error}") from error
    if done.returncode != 0:
        raise GhError(f"gh {' '.join(args)} exited {done.returncode}: {done.stderr.strip()}")
    return done.stdout


def window_run_ids(listing: str, now: datetime.datetime, hours: int) -> list[str]:
    """The ids of the successful runs created within `hours` of `now`, from `gh run list --json databaseId,createdAt,conclusion`."""
    since = now - datetime.timedelta(hours=hours)
    ids = []
    for run in json.loads(listing):
        created = datetime.datetime.fromisoformat(run["createdAt"].replace("Z", "+00:00"))
        if run.get("conclusion") == "success" and created >= since:
            ids.append(str(run["databaseId"]))
    return ids


def measure_window(hours: int, max_runs: int = MAX_RUNS, gh: Gh = _gh, now: datetime.datetime | None = None,
                   read: Callable[[Path], T] = shard_walls) -> dict[str, T]:
    """`read` (the shard walls, by default) of the window's newest `max_runs` successful merge-group runs that ran the
    matrix: run id -> what `read` made of the run's download. Each run is downloaded into a scratch directory of its own
    that is deleted before the next, so disk holds one run at a time. A run whose download fails raises `GhError` (the
    day is then UNMEASURED); a run with no shard artifact (an inert or a tooling change) is not a shard run and does
    not count toward `max_runs`."""
    listing = gh(["run", "list", "--workflow", WORKFLOW, "--event", EVENT, "--status", "success",
                  "--limit", "100", "--json", "databaseId,createdAt,conclusion"])
    runs: dict[str, T] = {}
    for run_id in window_run_ids(listing, now or datetime.datetime.now(datetime.timezone.utc), hours):
        if len(runs) >= max_runs:
            break
        with tempfile.TemporaryDirectory(prefix="shard-weights-") as scratch:
            try:
                gh(["run", "download", run_id, "--pattern", ARTIFACT_PREFIX + "*", "--dir", scratch])
            except GhError as error:
                # An inert run uploads nothing: `gh run download` then exits non-zero "no artifact matches". That is
                # not a failure of the day; any other reason is.
                if "no valid artifacts" not in str(error) and "no artifact" not in str(error).lower():
                    raise
            found = read(Path(scratch))
            _refuse_shards_without_trx(run_id, Path(scratch), found)
        if found:
            runs[run_id] = found
    return runs


def _refuse_shards_without_trx(run_id: str, run_dir: Path, found: object) -> None:
    """A run that uploaded SHARD artifacts (SHARD_ARTIFACTS) and yielded nothing to read ran shards whose times are lost:
    a ValueError naming it (UNMEASURED), never an inert run quietly left out. A tooling run's self-test verdict files
    are no shard: a run with only those ran no shard."""
    if not found and any(p.is_dir() and fnmatch.fnmatch(p.name, SHARD_ARTIFACTS) for p in run_dir.iterdir()):
        raise ValueError(f"run {run_id}: its {SHARD_ARTIFACTS} artifacts hold no trx, so its shards cannot be measured")


def gather(root: Path) -> dict[str, dict[str, Shard]]:
    """`root/<run id>/<artifact>/*.trx` -> run id -> shard walls, runs with no shard left out."""
    runs = {}
    for run_dir in sorted(p for p in root.iterdir() if p.is_dir()):
        walls = shard_walls(run_dir)
        _refuse_shards_without_trx(run_dir.name, run_dir, walls)
        if walls:
            runs[run_dir.name] = walls
    return runs


def duration_seconds(text: str, source: Path) -> float:
    """A trx `duration` attribute in seconds; ValueError naming the file for one that is not `[d.]hh:mm:ss[.f]`."""
    m = _DURATION.match(text or "")
    if m is None:
        raise ValueError(f"{source}: a result duration {text!r} is not [d.]hh:mm:ss[.fffffff]")
    return ((int(m["d"] or 0) * 24 + int(m["h"])) * 60 + int(m["m"])) * 60 + float(m["s"])


def class_seconds(trx: Path) -> dict[tuple[str, str], float]:
    """(assembly key, test class) -> the summed durations of the class's results in one trx. A definition whose
    `codeBase` is not a test assembly, or that names no class, and a result with no definition, are a ValueError naming
    the file: a weight the shard hook cannot key is a weight nothing would ever use."""
    root = trx_root(trx)
    owner: dict[str, tuple[str, str]] = {}
    for unit in root.iter(f"{_TRX_NS}UnitTest"):
        method = unit.find(f"{_TRX_NS}TestMethod")
        code_base = method.get("codeBase", "") if method is not None else ""
        cls = method.get("className", "") if method is not None else ""
        m = TEST_ASSEMBLY.search(code_base)
        if m is None or not cls:
            raise ValueError(f"{trx}: test {unit.get('name')!r} names no test assembly and class "
                             f"(codeBase {code_base!r}, className {cls!r})")
        owner[unit.get("id", "")] = (m["key"], cls)
    seconds: dict[tuple[str, str], float] = {}
    for result in root.iter(f"{_TRX_NS}UnitTestResult"):
        key = owner.get(result.get("testId", ""))
        if key is None:
            raise ValueError(f"{trx}: the result {result.get('testName')!r} has no test definition")
        seconds[key] = seconds.get(key, 0.0) + duration_seconds(result.get("duration", ""), trx)
    return seconds


def run_class_seconds(run_dir: Path) -> dict[str, dict[tuple[str, str], float]]:
    """One run: OS -> (assembly, class) -> the class's seconds over every trx of that OS's `test-results-*` artifacts.
    Each OS of a run is one observation of every class it ran; a run with no trx is empty."""
    by_os: dict[str, dict[tuple[str, str], float]] = {}
    for artifact in sorted(p for p in run_dir.iterdir() if p.is_dir() and p.name.startswith(ARTIFACT_PREFIX)):
        for trx in sorted(artifact.rglob("*.trx")):
            seconds = by_os.setdefault(os_of(artifact.name), {})
            for key, value in class_seconds(trx).items():
                seconds[key] = seconds.get(key, 0.0) + value
    return by_os


def weights(observations: list[tuple[str, dict[tuple[str, str], float]]],
            families: list[Family]) -> dict[tuple[str, str], float]:
    """Each class's MEDIAN over the observations that ran it, rounded to a tenth of a second. An observation is (the OS
    that ran it, its class seconds); a one-leg family is weighed on its own leg's observations only, so
    the other leg's (a run before the family left it, or a stray) never moves its weight."""
    seen: dict[tuple[str, str], list[float]] = {}
    for os_name, observation in observations:
        for key, value in observation.items():
            if not one_leg_families.off_leg(families, key[0], key[1], os_name):
                seen.setdefault(key, []).append(value)
    return {key: round(statistics.median(values), 1) for key, values in seen.items()}


def render_weights(classes: dict[tuple[str, str], float], source: str) -> str:
    """The weights file's text: sorted, one class a line, LF, so a regeneration's diff is the classes that moved."""
    if not classes:
        raise ValueError("no class weight was read: a weights file over nothing would put every class at the default")
    default = max(0.1, round(statistics.median(classes.values()), 1))
    assemblies: dict[str, dict[str, float]] = {}
    for (assembly, cls), value in sorted(classes.items()):
        assemblies.setdefault(assembly, {})[cls] = value
    blocks = []
    for assembly, members in assemblies.items():
        rows = ",\n".join(f"      {json.dumps(cls)}: {value}" for cls, value in members.items())
        blocks.append(f"    {json.dumps(assembly)}: {{\n{rows}\n    }}")
    return (f'{{\n  "schema": {WEIGHTS_SCHEMA},\n  "source": {json.dumps(source)},\n  "default_seconds": {default},\n'
            f'  "assemblies": {{\n' + ",\n".join(blocks) + "\n  }\n}\n")


def generate(from_dir: Path | None, out: Path, families: list[Family], runs: int = GENERATE_RUNS, gh: Gh = _gh) -> str:
    """Write the weights file from `from_dir`'s runs (DIR/<run id>/<artifact>/*.trx) or the newest `runs` successful
    merge-group runs; return the line that says what it read. Raises GhError, ValueError, UnreadableTrx or OSError
    when it cannot read them, and writes nothing then."""
    if from_dir is not None:
        read = {}
        for p in sorted(q for q in from_dir.iterdir() if q.is_dir()):
            read[p.name] = run_class_seconds(p)
            _refuse_shards_without_trx(p.name, p, read[p.name])
    else:
        read = measure_window(GENERATE_HOURS, runs, gh, read=run_class_seconds)
    read = {run_id: by_os for run_id, by_os in read.items() if by_os}
    if not read:
        raise ValueError("no merge-group run with test results was read")
    observations = [(os_name, seconds) for by_os in read.values() for os_name, seconds in by_os.items()]
    classes = weights(observations, families)
    source = (f"scripts/shard_weights.py generate: the median over {len(observations)} observation(s) (a run on one OS) "
              f"of merge-group run(s) {", ".join(sorted(read))}"
              + ("; " + ", ".join(f"{f.stem}* on the {f.leg} leg only" for f in families) if families else ""))
    text = render_weights(classes, source)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(text, encoding="utf-8", newline="\n")
    shown = out.resolve()
    shown = shown.relative_to(REPO_ROOT) if shown.is_relative_to(REPO_ROOT) else shown
    return f"=== WEIGHTS: {len(classes)} class(es) from {len(observations)} observation(s) -> {shown.as_posix()} ==="


def weighted_shards_in_force(repo: Path = REPO_ROOT) -> bool:
    """Does the merge group shard by the weights file? True when the weights file exists and build-and-test.yml names the
    shard variable its test framework reads."""
    workflow = repo / WORKFLOW_FILE
    return (repo / WEIGHTS_FILE).is_file() and workflow.is_file() and SHARD_ENV in workflow.read_text(encoding="utf-8")


def report(from_dir: Path | None, hours: int, threshold: float, max_runs: int = MAX_RUNS, gh: Gh = _gh,
           repo: Path = REPO_ROOT, now: datetime.datetime | None = None) -> tuple[str, int]:
    """The verdict line and exit code of the `report` command. `now` is the window's end (the wall clock when None); a
    caller with planted runs passes the clock they were dated against, or the window leaves them behind."""
    if from_dir is None and not weighted_shards_in_force(repo):
        return (f"=== SHARD SPREAD: NOT MEASURED -- the merge group does not shard by {WEIGHTS_FILE} yet (PB4328, PB4329): "
                "its spread is the name split's, which no regeneration changes ===", 0)
    try:
        weights = read_weights(repo)
        if from_dir is not None:
            return verdict(gather(from_dir), hours, weights, threshold)
        return verdict(measure_window(hours, max_runs, gh, now), hours, weights, threshold, max_runs)
    except (GhError, ValueError, UnreadableTrx, OSError) as error:
        return f"=== SHARD SPREAD: UNMEASURED -- {error} ===", 2


# -- the self-test -----------------------------------------------------------------------------------------------------

_TRX = ('<?xml version="1.0" encoding="UTF-8"?><TestRun xmlns="http://microsoft.com/schemas/VisualStudio/TeamTest/2010">'
        '<Times creation="{start}" queuing="{start}" start="{start}" finish="{finish}" />'
        '<Results>{results}</Results><TestDefinitions>{units}</TestDefinitions></TestRun>')


def _write_trx(path: Path, seconds: int, assemblies: tuple[str, ...] = ("Unit",),
               tests: tuple[tuple[str, str, int], ...] | None = None) -> None:
    """A trx whose run took `seconds`, its times spelled as .NET writes them (seven fractional digits, an offset), with
    one test definition and one result of each of `tests` (assembly, class, seconds); by default a zero-second test of
    class `N.C<i>` of each of `assemblies` (none: the trx of an assembly the deal gave the shard no class of)."""
    path.parent.mkdir(parents=True, exist_ok=True)
    start = datetime.datetime(2026, 10, 31, 4, 0, 0, tzinfo=datetime.timezone.utc)
    finish = start + datetime.timedelta(seconds=seconds)
    fmt = lambda t: t.strftime("%Y-%m-%dT%H:%M:%S") + ".1234567+00:00"  # noqa: E731
    tests = tests if tests is not None else tuple((a, f"N.C{i}", 0) for i, a in enumerate(assemblies))
    units = "".join(f'<UnitTest name="T{i}" id="id{i}"><TestMethod codeBase="D:\\a\\bin\\WiseOwl.Cobol.Tests.{a}.dll" '
                    f'className="{cls}" name="M" /></UnitTest>' for i, (a, cls, _) in enumerate(tests))
    results = "".join(f'<UnitTestResult testId="id{i}" testName="T{i}" duration="00:00:{s:02d}" outcome="Passed" />'
                      for i, (_, _, s) in enumerate(tests))
    path.write_text(_TRX.format(start=fmt(start), finish=fmt(finish), units=units, results=results),
                    encoding="utf-8", newline="\n")


def _write_class_trx(path: Path, results: list[tuple[str, str, str]]) -> None:
    """A trx of `results` (code base, class, duration), one test definition and one result each, as the trx logger writes
    them: `<UnitTest><TestMethod codeBase= className=>` under `<TestDefinitions>`, `<UnitTestResult duration=>`."""
    path.parent.mkdir(parents=True, exist_ok=True)
    units = "".join(f'<UnitTest name="{cls}.M{i}" id="id{i}"><TestMethod codeBase="{code_base}" className="{cls}" '
                    f'name="M{i}" /></UnitTest>' for i, (code_base, cls, _) in enumerate(results))
    rows = "".join(f'<UnitTestResult testId="id{i}" testName="{cls}.M{i}" duration="{duration}" outcome="Passed" />'
                   for i, (_, cls, duration) in enumerate(results))
    path.write_text('<?xml version="1.0" encoding="utf-8"?><TestRun xmlns="http://microsoft.com/schemas/VisualStudio/'
                    f'TeamTest/2010"><Results>{rows}</Results><TestDefinitions>{units}</TestDefinitions></TestRun>',
                    encoding="utf-8", newline="\n")


def self_test() -> int:
    failures: list[str] = []

    def check(label: str, got, want) -> None:
        if got != want:
            failures.append(f"{label}: got {got!r}, want {want!r}")

    with tempfile.TemporaryDirectory(prefix="shard-weights-selftest-") as scratch:
        root = Path(scratch) / "runs"
        # Run 1: Linux 100/100/400 (mean 200, spread 2.0), Windows 150/150 (1.0). Two trx in one artifact are summed.
        _write_trx(root / "1" / "test-results-Linux-a" / "x.trx", 100)
        _write_trx(root / "1" / "test-results-Linux-b" / "x.trx", 40)
        _write_trx(root / "1" / "test-results-Linux-b" / "nested" / "y.trx", 60)
        _write_trx(root / "1" / "test-results-Linux-c" / "x.trx", 400)
        _write_trx(root / "1" / "test-results-Windows-a" / "x.trx", 150)
        _write_trx(root / "1" / "test-results-Windows-b" / "x.trx", 150)
        (root / "1" / "test-results-Windows-logs").mkdir()          # an artifact with no trx has no time to divide
        (root / "1" / "unrelated-artifact").mkdir()                 # not a shard
        (root / "2").mkdir()                                        # an inert run: no artifact at all
        _write_trx(root / "3" / "test-results-Linux-a" / "x.trx", 100)
        _write_trx(root / "3" / "test-results-Linux-b" / "x.trx", 110)

        unit = Weights(frozenset({"Unit"}), frozenset(), ())
        c0 = {("Unit", "N.C0"): 0.0}
        check("trx_times reads .NET's seven-digit fractions", trx_times(root / "1" / "test-results-Linux-a" / "x.trx"), 100.0)
        check("shard_walls", shard_walls(root / "1"),
              {"test-results-Linux-a": Shard(100.0, unit.assemblies, c0),
               "test-results-Linux-b": Shard(100.0, unit.assemblies, c0),
               "test-results-Linux-c": Shard(400.0, unit.assemblies, c0),
               "test-results-Windows-a": Shard(150.0, unit.assemblies, c0),
               "test-results-Windows-b": Shard(150.0, unit.assemblies, c0)})
        runs = gather(root)
        check("gather leaves out the inert run", sorted(runs), ["1", "3"])
        check("os_of", os_of("test-results-Windows-conformance-rest"), "Windows")

        line, code = verdict(runs, 24, unit)
        check("worst spread over 1.5 is OVER and exits 1", code, 1)
        check("the verdict names the run, the OS and the slowest shard",
              ("2.00x OVER" in line, "run 1, Linux: slowest test-results-Linux-c 400 s, mean 200 s over 3 shards" in line, "2 run(s)" in line),
              (True, True, True))
        line, code = verdict({"3": runs["3"]}, 24, unit)
        check("a balanced run is WITHIN and exits 0", (code, "WITHIN" in line, "1.05x" in line), (0, True, True))
        line, code = verdict({"1": runs["1"]}, 24, unit, threshold=2.0)
        check("exactly the threshold is WITHIN, not OVER", (code, "WITHIN" in line), (0, True))
        line, code = verdict({}, 24, unit)
        check("no shard run is NOT MEASURED and exits 0", (code, "NOT MEASURED" in line), (0, True))
        line, code = verdict({"9": {"test-results-Linux-only": Shard(50.0, unit.assemblies)}}, 24, unit)
        check("one shard of an OS has no spread, and a window that read shards and measured none is UNMEASURED",
              (code, "UNMEASURED" in line, "no spread was measured" in line), (2, True, True))

        # THE POPULATION: the spread is measured over the assemblies the weights deal, never a subset.
        # A run in which Windows runs Unit alone (the store holds Conformance's and
        # Characterization's passes), its shards' walls the deal's Unit share; Linux runs every assembly.
        three = Weights(frozenset({"Characterization", "Conformance", "Unit"}), frozenset(), ())
        everything = ("Characterization", "Conformance", "Unit")
        replay = Path(scratch) / "replay"
        for k, wall in enumerate((78, 81, 71, 162, 79, 101, 117), 1):
            _write_trx(replay / "43430492045" / f"test-results-Windows-shard-{k}" / "Unit.trx", wall, ("Unit",))
        for k, wall in enumerate((342, 433, 264, 295, 292), 1):
            _write_trx(replay / "43430492045" / f"test-results-Linux-shard-{k}" / "all.trx", wall, everything)
        replayed = gather(replay)
        line, code = verdict(replayed, 24, three)
        check("a leg that ran a subset of the dealt assemblies is PARTIAL: left out and named, the full leg decides",
              (code, "1.33x WITHIN" in line, "run 43430492045, Linux" in line,
               "1 partial (run, OS) left out, a subset of the dealt Characterization+Conformance+Unit: "
               "run 43430492045 Windows ran Unit" in line), (0, True, True, True))
        line, code = verdict(replayed, 24, unit)
        check("the same Windows shards over a deal of Unit alone are measured, and OVER (1.65x)",
              (code, "1.65x OVER" in line, "Windows: slowest test-results-Windows-shard-4 162 s" in line), (1, True, True))
        rest = {f"test-results-Windows-shard-{k}": Shard(300.0, frozenset({"Characterization", "Conformance"}))
                for k in (1, 2)}
        line, code = verdict({"43430492045": {k: v for k, v in replayed["43430492045"].items() if "Windows" in k},
                              "7": rest}, 24, three)
        check("a window of partial legs only, its assemblies covered across runs, is UNMEASURED (exit 2) and names each "
              "(kb/Work PB5468 R1-1: a report that measured nothing is never a green)",
              (code, "UNMEASURED" in line, "no spread was measured" in line, "run 43430492045 Windows ran Unit" in line,
               "run 7 Windows ran Characterization+Conformance" in line), (2, True, True, True, True))
        split = {"test-results-Linux-a": Shard(100.0, frozenset({"Unit"})),
                 "test-results-Linux-b": Shard(100.0, frozenset({"Conformance"}))}
        line, code = verdict({"5": split}, 24, Weights(frozenset({"Conformance", "Unit"}), frozenset(), ()))
        check("an OS's assemblies are the union of its shards' (each shard runs its classes of each assembly)",
              (code, "1.00x WITHIN" in line, "partial" in line), (0, True, False))
        try:
            verdict(replayed, 24, Weights(three.assemblies | {"Retired"}, frozenset(), ()))
            check("a dealt assembly no shard of the window ran is refused", "accepted", "ValueError")
        except ValueError as error:
            check("a dealt assembly no shard of the window ran is refused, naming it and the remedy",
                  ("deals Retired" in str(error), "generate" in str(error)), (True, True))
        empty = replay / "e" / "test-results-Linux-shard-1" / "Characterization.trx"
        _write_trx(empty, 1, ())
        check("the trx of an assembly the deal gave the shard nothing of names no assembly",
              shard_walls(replay / "e")["test-results-Linux-shard-1"].assemblies, frozenset())

        # STALE: the population outgrew the weights. Two shards of an even 100 s wall each (spread
        # 1.00x); 20 s of their 180 class seconds are a class the file does not name, 0.22 of the mean shard's 90 s.
        # The deal meets that class blind, so the report says so before the spread does, names it and the remedy.
        grown = Path(scratch) / "grown"
        _write_trx(grown / "51" / "test-results-Linux-shard-1" / "Unit.trx", 100, tests=(("Unit", "N.Old", 50),
                                                                                          ("Unit", "N.Old2", 40)))
        _write_trx(grown / "51" / "test-results-Linux-shard-2" / "Unit.trx", 100, tests=(("Unit", "N.Old3", 50),
                                                                                          ("Unit", "N.New", 20),
                                                                                          ("Unit", "N.Older", 20)))
        _write_trx(grown / "52" / "test-results-Windows-shard-1" / "Unit.trx", 100, tests=(("Unit", "N.Huge", 59),))
        _write_trx(grown / "52" / "test-results-Windows-shard-2" / "Unit.trx", 100, tests=())
        weighed = Weights(frozenset({"Unit"}), frozenset({("Unit", "N.Old"), ("Unit", "N.Old2"), ("Unit", "N.Old3"),
                                                          ("Unit", "N.Older")}), ())
        grew = gather(grown)
        check("a class's seconds are read per shard as generate reads them", grew["51"]["test-results-Linux-shard-2"].seconds,
              {("Unit", "N.Old3"): 50.0, ("Unit", "N.New"): 20.0, ("Unit", "N.Older"): 20.0})
        line, code = verdict({"51": grew["51"]}, 24, weighed)
        check("unweighted work above the limit is STALE (exit 1) though the spread is WITHIN, naming the class and remedy",
              (code, "1.00x WITHIN" in line, "unweighted work 0.22 of a mean shard (> 0.10; run 51, Linux: 1 class(es)" in line,
               "the heaviest N.New 20 s" in line, "STALE, regenerate it (shard_weights.py generate)" in line),
              (1, True, True, True, True))
        line, code = verdict({"51": grew["51"]}, 24, Weights(weighed.assemblies, weighed.classes | {("Unit", "N.New")}, ()))
        check("the same shards over weights that name the class are WITHIN and not STALE",
              (code, "unweighted work 0.00 of a mean shard (<= 0.10" in line, "STALE" in line), (0, True, False))
        line, code = verdict({"51": grew["51"]}, 24, weighed, unweighted_limit=20 / 90)
        check("unweighted work exactly at the limit is not STALE", (code, "STALE" in line), (0, False))
        line, code = verdict(grew, 24, weighed)
        check("the worst unweighted (run, OS) of the window is the one named (Windows: 59 s of a 29.5 s mean shard)",
              (code, "unweighted work 2.00 of a mean shard (> 0.10; run 52, Windows" in line, "N.Huge 59 s" in line),
              (1, True, True))

        # report --from-dir, over the weights file of the repository it is given; the failure arms: an unreadable trx,
        # a missing directory and a weights file that names no assembly are UNMEASURED, exit 2.
        dealt_repo = Path(scratch) / "dealt-repo"
        (dealt_repo / WEIGHTS_FILE).parent.mkdir(parents=True)
        (dealt_repo / WEIGHTS_FILE).write_text('{"assemblies": {"Unit": {"N.A": 1.0}}}', encoding="utf-8", newline="\n")
        (dealt_repo / one_leg_families.DECLARATION).parent.mkdir(parents=True, exist_ok=True)
        (dealt_repo / one_leg_families.DECLARATION).write_text(
            '{"schema": 1, "families": [{"assembly": "Unit", "stem": "N.Fam_P", "leg": "Linux"}]}', encoding="utf-8", newline="\n")
        check("read_weights reads the weights file's assemblies, the classes it weighs and the one-leg families",
              read_weights(dealt_repo), Weights(frozenset({"Unit"}), frozenset({("Unit", "N.A")}),
                                                (Family("Unit", "N.Fam_P", "Linux"),)))
        check("report --from-dir", report(root, 24, THRESHOLD, repo=dealt_repo)[1], 1)
        (root / "4" / "test-results-Linux-bad").mkdir(parents=True)
        bad = root / "4" / "test-results-Linux-bad" / "x.trx"
        bad.write_text('<TestRun xmlns="http://microsoft.com/schemas/VisualStudio/TeamTest/2010"/>', encoding="utf-8", newline="\n")
        line, code = report(root, 24, THRESHOLD, repo=dealt_repo)
        check("a trx without <Times> is UNMEASURED, never zero", (code, "UNMEASURED" in line, "<Times" in line), (2, True, True))
        bad.write_text("<torn", encoding="utf-8", newline="\n")
        line, code = report(root, 24, THRESHOLD, repo=dealt_repo)
        check("a torn trx is UNMEASURED and the line names the file", (code, "UNMEASURED" in line, "x.trx" in line), (2, True, True))
        check("a missing directory is UNMEASURED", report(Path(scratch) / "absent", 24, THRESHOLD, repo=dealt_repo)[1], 2)
        lost = Path(scratch) / "lost"
        (lost / "8" / "test-results-Linux-shard-1").mkdir(parents=True)
        (lost / "8" / "test-results-Linux-shard-1" / "harness.log").write_text("x", encoding="utf-8", newline="\n")
        line, code = report(lost, 24, THRESHOLD, repo=dealt_repo)
        check("a run whose shard artifacts hold no trx is UNMEASURED and named, never an inert run left out (R1-1)",
              (code, "UNMEASURED" in line, "run 8:" in line), (2, True, True))
        tooling = Path(scratch) / "tooling"
        (tooling / "9" / "test-results-Linux-audits-selftests").mkdir(parents=True)
        (tooling / "9" / "test-results-Linux-audits-selftests" / "self-tests.linux.default.json").write_text(
            "{}", encoding="utf-8", newline="\n")
        check("a run whose only artifacts are self-test verdict files ran no shard: it is no shard run, never UNMEASURED",
              gather(tooling), {})
        line, code = report(replay, 24, THRESHOLD, repo=Path(scratch) / "no-repo")
        check("no weights file is UNMEASURED: a spread needs the population it is over", (code, "UNMEASURED" in line), (2, True))

        # measure_window / window_run_ids with a fake gh.
        now = datetime.datetime(2026, 10, 31, 12, 0, tzinfo=datetime.timezone.utc)
        listing = json.dumps([
            {"databaseId": 11, "createdAt": "2026-10-31T09:00:00Z", "conclusion": "success"},
            {"databaseId": 12, "createdAt": "2026-10-31T10:00:00Z", "conclusion": "failure"},
            {"databaseId": 13, "createdAt": "2026-10-29T10:00:00Z", "conclusion": "success"},
            {"databaseId": 14, "createdAt": "2026-10-31T08:00:00Z", "conclusion": "success"},
            {"databaseId": 15, "createdAt": "2026-10-31T07:00:00Z", "conclusion": "success"},
        ])
        check("window_run_ids keeps successful runs inside the window", window_run_ids(listing, now, 24), ["11", "14", "15"])
        calls: list[list[str]] = []
        scratches: list[Path] = []

        def fake_gh(args: list[str]) -> str:
            calls.append(args)
            if args[:2] == ["run", "list"]:
                return listing
            target = Path(args[args.index("--dir") + 1])
            scratches.append(target)
            _write_trx(target / "test-results-Linux-a" / "x.trx", 10)
            _write_trx(target / "test-results-Linux-b" / "x.trx", 40)
            return ""

        runs = measure_window(24, 8, fake_gh, now)
        check("measure_window reads the window's runs", sorted(runs), ["11", "14", "15"])
        check("measure_window reads each run's shard walls", runs["11"],
              {"test-results-Linux-a": Shard(10.0, unit.assemblies, c0), "test-results-Linux-b": Shard(40.0, unit.assemblies, c0)})
        check("measure_window asks for the merge group's successful runs of the workflow",
              ("--workflow" in calls[0] and WORKFLOW in calls[0] and EVENT in calls[0] and "success" in calls[0]), True)
        check("measure_window downloads only the shard artifacts", calls[1][:4], ["run", "download", "11", "--pattern"])
        check("measure_window deletes each run's download before the next (disk holds one run)",
              [p.exists() for p in scratches], [False, False, False])
        calls.clear()
        capped = measure_window(24, 2, fake_gh, now)
        check("measure_window stops at max_runs, newest first", (sorted(capped), len(calls)), (["11", "14"], 3))
        line, code = verdict(capped, 24, unit, cap=2)
        check("a capped read says so", (code, "the newest 2 of the last 24 h" in line), (1, True))
        line, code = verdict(capped, 24, unit, cap=8)
        check("an uncapped read does not", "the newest" in line, False)

        def inert_gh(args: list[str]) -> str:
            if args[:2] == ["run", "list"]:
                return listing
            raise GhError("gh run download 11: no valid artifacts found to download")

        check("a run with no artifact is not a failure and does not count", measure_window(24, 8, inert_gh, now), {})

        def broken_gh(args: list[str]) -> str:
            raise GhError("HTTP 502")

        # report(): the live report measures only while the merge group shards by the weights file.
        repo = Path(scratch) / "repo"
        (repo / ".github" / "workflows").mkdir(parents=True)
        (repo / "tests" / "_shared").mkdir(parents=True)
        workflow = repo / WORKFLOW_FILE
        workflow.write_text("name: ci" + "\n", encoding="utf-8", newline="\n")
        check("no weights file: not in force", weighted_shards_in_force(repo), False)
        line, code = report(None, 24, THRESHOLD, 8, broken_gh, repo)
        check("a name-split matrix is NOT MEASURED, green, and never calls gh", (code, "NOT MEASURED" in line, "PB4329" in line), (0, True, True))
        (repo / WEIGHTS_FILE).write_text("{}", encoding="utf-8", newline="\n")
        check("a weights file the workflow does not use: not in force", weighted_shards_in_force(repo), False)
        workflow.write_text("env:" + "\n" + f"  {SHARD_ENV}: 1/5" + "\n", encoding="utf-8", newline="\n")
        check("weights file and shard variable: in force", weighted_shards_in_force(repo), True)
        line, code = report(None, 24, THRESHOLD, 8, fake_gh, repo, now)
        check("a weights file that names no assembly is UNMEASURED", (code, "UNMEASURED" in line, "no assembly" in line),
              (2, True, True))
        (repo / WEIGHTS_FILE).write_text('{"assemblies": {"Unit": {"N.A": 1.0}}}', encoding="utf-8", newline="\n")
        line, code = report(None, 24, THRESHOLD, 8, fake_gh, repo, now)
        check("a missing one-leg declaration is UNMEASURED naming it, never read as no family",
              (code, "UNMEASURED" in line, one_leg_families.DECLARATION in line), (2, True, True))
        (repo / one_leg_families.DECLARATION).parent.mkdir(parents=True, exist_ok=True)
        (repo / one_leg_families.DECLARATION).write_text('{"schema": 1, "families": []}', encoding="utf-8", newline="\n")
        line, code = report(None, 24, THRESHOLD, 8, broken_gh, repo, now)
        check("a gh failure is UNMEASURED and exits 2", (code, "UNMEASURED" in line and "HTTP 502" in line), (2, True))
        line, code = report(None, 24, THRESHOLD, 8, fake_gh, repo, now)
        check("the live report measures", (code, "OVER" in line), (1, True))
        # The planted runs are dated against the fixed `now`. The arm above is the guard: the wall clock is past every
        # planted run, so a report() that dropped `now` and read the wall clock would find its window empty and answer
        # NOT MEASURED there (it went red that way at 2026-11-01T09:00Z). This arm only checks that the
        # window's end follows a clock passed in two days later; on its own it would also pass with that regression.
        line, code = report(None, 24, THRESHOLD, 8, fake_gh, repo, now + datetime.timedelta(days=2))
        check("the live report's window ends at the clock it is given", (code, "NOT MEASURED" in line), (0, True))

        # generate: the weights file.
        win = "D:\\a\\COBOL\\COBOL\\tests\\WiseOwl.Cobol.Tests.Unit\\bin\\Release\\net11.0\\WiseOwl.Cobol.Tests.Unit.dll"
        lin = "/home/runner/work/COBOL/COBOL/tests/WiseOwl.Cobol.Tests.Conformance/bin/Debug/net11.0/WiseOwl.Cobol.Tests.Conformance.dll"
        check("duration_seconds reads hours, minutes, fractions and days",
              [duration_seconds(t, Path("x")) for t in ("00:00:01.5000000", "00:01:00", "1.00:00:00.25")], [1.5, 60.0, 86400.25])
        gen = Path(scratch) / "gen"
        # Run 1: Windows sums a class over its results (2 + 3) and over two trx (4 + 6); Linux, its two trx, likewise.
        _write_class_trx(gen / "1" / "test-results-Windows-shard-1" / "Unit.trx",
                         [(win, "N.A", "00:00:02"), (win, "N.A", "00:00:03"), (win, "N.B", "00:00:04")])
        _write_class_trx(gen / "1" / "test-results-Windows-shard-2" / "Unit.trx", [(win, "N.B", "00:00:06")])
        _write_class_trx(gen / "1" / "test-results-Linux-shard-1" / "Conformance.trx", [(lin, "C.N_P0", "00:00:10")])
        _write_class_trx(gen / "1" / "test-results-Linux-shard-2" / "inv1-strong.trx", [(lin, "C.N_P0", "00:00:20")])
        (gen / "1" / "unrelated").mkdir()
        _write_class_trx(gen / "2" / "test-results-Windows-shard-1" / "Unit.trx", [(win, "N.A", "00:00:07"), (win, "N.B", "00:00:01")])
        (gen / "3").mkdir()                                          # an inert run: no artifact at all
        check("class_seconds keys a class by its assembly and sums its results",
              class_seconds(gen / "1" / "test-results-Windows-shard-1" / "Unit.trx"), {("Unit", "N.A"): 5.0, ("Unit", "N.B"): 4.0})
        by_os = run_class_seconds(gen / "1")
        check("run_class_seconds is one observation per OS, every trx of its artifacts summed (INV-1's re-run included)",
              by_os, {"Windows": {("Unit", "N.A"): 5.0, ("Unit", "N.B"): 10.0}, "Linux": {("Conformance", "C.N_P0"): 30.0}})
        check("weights is the median over the observations that ran the class",
              weights([("Windows", {("U", "A"): 5.0, ("U", "B"): 10.0}), ("Linux", {("U", "A"): 7.0, ("U", "B"): 1.0}),
                       ("Linux", {("U", "A"): 6.04})], []),
              {("U", "A"): 6.0, ("U", "B"): 5.5})
        # ONE-LEG FAMILIES: a family is weighed on its own leg's observations only; every other class
        # on both legs'. A Windows observation of the Linux family (a run before it left Windows) moves nothing.
        linux_family = [Family("U", "N.Fam_P", "Linux")]
        check("weights weighs a one-leg family on its own leg's observations only, every other class on both",
              weights([("Windows", {("U", "N.Fam_P0"): 900.0, ("U", "A"): 4.0}),
                       ("Linux", {("U", "N.Fam_P0"): 300.0, ("U", "A"): 6.0}),
                       ("Linux", {("U", "N.Fam_P0"): 340.0, ("U", "A"): 8.0}),
                       ("Windows", {("V", "N.Fam_P0"): 50.0})], linux_family),
              {("U", "N.Fam_P0"): 320.0, ("U", "A"): 6.0, ("V", "N.Fam_P0"): 50.0})
        check("a family observed on no run of its own leg has no weight (the deal meets it at the default)",
              weights([("Windows", {("U", "N.Fam_P0"): 900.0})], linux_family), {})
        # the report's unweighted share leaves the other leg's family out of the mean shard's seconds too
        stray = {"test-results-Windows-shard-1": Shard(10.0, frozenset({"U"}), {("U", "N.Fam_P0"): 900.0, ("U", "A"): 5.0}),
                 "test-results-Windows-shard-2": Shard(10.0, frozenset({"U"}), {("U", "A"): 5.0})}
        blind = unweighted(stray, frozenset({("U", "A")}), lambda k: one_leg_families.off_leg(linux_family, k[0], k[1], "Windows"))
        check("unweighted work does not count a one-leg family on the other leg's shards",
              (blind.share, blind.classes), (0.0, 0))
        blind = unweighted(stray, frozenset({("U", "A")}), lambda k: False)
        check("unweighted work counts it where no family is declared", blind.classes, 1)
        out = Path(scratch) / "weights.json"
        line = generate(gen, out, [])
        written = json.loads(out.read_text(encoding="utf-8"))
        check("generate writes schema 1, every assembly's classes and the median class as the default",
              (written["schema"], written["assemblies"], written["default_seconds"]),
              (WEIGHTS_SCHEMA, {"Conformance": {"C.N_P0": 30.0}, "Unit": {"N.A": 6.0, "N.B": 5.5}}, 6.0))
        check("generate says what it read, and the inert run is no observation",
              ("3 class(es) from 3 observation(s)" in line, "runs 1, 2" in written["source"] or "run(s) 1, 2" in written["source"]),
              (True, True))
        check("the weights file is sorted, one class a line, LF-ended (a regeneration diffs by class)",
              out.read_bytes().count(b"\n"), 14)
        before = out.read_bytes()
        generate(gen, out, [])
        check("generate is deterministic", out.read_bytes(), before)
        foreign = Path(scratch) / "foreign"
        _write_class_trx(foreign / "1" / "test-results-Linux-shard-1" / "x.trx", [("/tmp/Other.dll", "N.A", "00:00:01")])
        (Path(scratch) / "inert-only" / "9").mkdir(parents=True)
        accepted = []
        for label, root in (("a codeBase that is no test assembly", foreign), ("a window of inert runs only", Path(scratch) / "inert-only")):
            try:
                generate(root, out, [])
                accepted.append(label)
            except ValueError:
                pass
        check("generate refuses a codeBase it cannot key and a window with no test results, and keeps the file it had",
              (accepted, out.read_bytes() == before), ([], True))
        try:
            duration_seconds("1 s", Path("t.trx"))
            check("a malformed duration is refused", "accepted", "ValueError")
        except ValueError as error:
            check("a malformed duration names the file", "t.trx" in str(error), True)

    if failures:
        print("shard_weights self-test FAILED:\n  " + "\n  ".join(failures))
        return 1
    print("shard_weights self-test: ok")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="How evenly the merge group's shards divide the test work.")
    parser.add_argument("--self-test", action="store_true", help="run the planted cases")
    sub = parser.add_subparsers(dest="command")
    rep = sub.add_parser("report", help="the spread of the window's merge-group shards; exit 1 when OVER, 2 when UNMEASURED")
    rep.add_argument("--hours", type=int, default=DEFAULT_HOURS, help="the window, in hours (default %(default)s)")
    rep.add_argument("--threshold", type=float, default=THRESHOLD, help="the spread above which it is OVER (default %(default)s)")
    rep.add_argument("--max-runs", type=int, default=MAX_RUNS, help="the most shard runs to read, newest first (default %(default)s)")
    rep.add_argument("--from-dir", type=Path, help="read trx from DIR/<run id>/<artifact>/ instead of downloading")
    gen = sub.add_parser("generate", help=f"write {WEIGHTS_FILE} from merge-group trx; exit 2 when they cannot be read")
    gen.add_argument("--runs", type=int, default=GENERATE_RUNS, help="the newest successful runs to read (default %(default)s)")
    gen.add_argument("--from-dir", type=Path, help="read trx from DIR/<run id>/<artifact>/ instead of downloading")
    gen.add_argument("--out", type=Path, default=REPO_ROOT / WEIGHTS_FILE, help="the file to write (default the weights file)")
    args = parser.parse_args(argv)
    if args.self_test:
        return self_test()
    if args.command == "generate":
        try:
            print(generate(args.from_dir, args.out, one_leg_families.read(), args.runs))
        except (GhError, ValueError, UnreadableTrx, OSError) as error:
            print(f"=== WEIGHTS: NOT WRITTEN -- {error} ===")
            return 2
        return 0
    if args.command != "report":
        parser.error("a command (report, generate) or --self-test is required")
    line, code = report(args.from_dir, args.hours, args.threshold, args.max_runs)
    print(line)
    return code


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
