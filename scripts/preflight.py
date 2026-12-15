#!/usr/bin/env python3
"""preflight.py - THE GATE'S PREFLIGHT, RUN BEFORE `READY` (DESIGN-test-build-ci.md section 3.14.15).

    python scripts/preflight.py             # builds the gate's solution filter itself, then runs the classes

The classes scripts/build_targets.json declares per test target as `preflight` (buildgraph `Graph.preflight`, the one
source; there is no list here) are the cases whose red means a derived or pinned file is stale: an emitted-C# snapshot, the
architecture-edges pin, the runtime ABI pin, the listing schema. The gate runs them first and ends RED in seconds when one
is red; an implementer who reports READY without running them pays a whole gate and a fix round.
This runs them the way the gate does, so the two cannot disagree:
  * it runs BelowNormal and holds a slot of the CHECK POOL for its life (`capacity.hold_check`, its main's first act;
    DESIGN-test-build-ci.md section 3.14.6), whoever starts it, so N agents' READY proofs never build at once beside a gate;
  * it BUILDS first (`Host.build`, the gate's incremental build), so the verdict is of the tree as it is now, never of
    binaries an earlier edit left; run it LAST, on the committed head;
  * each declaring assembly's host is the gate's own (`Host.run_host`: `dotnet test <built dll>`, the classes handed as the
    retry file the gate hands, `gate_legs.TRUNCATION`), in the gate's one host environment (`gate_host.host_env`, which
    drops every WISEOWL_COBOL_* variable, so a caller's WISEOWL_COBOL_UPDATE_* switch can never turn a snapshot or schema
    comparison into a re-record that passes);
  * a host's trx is read by the gate's own RED rules (`gate_legs.read_preflight`), its failed cases classed by the
    gate's table over the run's one judgement of its red hosts (`gate_legs.host_judgement`): a case a host-resource
    signature explains, or one the harness could not observe, is no red and no pass (DESIGN-landing-pipeline.md
    section 3.1);
  * a RED line says what it observed in the gate's own words (`gate_legs.observed`): the first failed case's own named
    cause, and the meaning of a declared class's red only of a red no message explains.
THE DRIFT STAGE (DESIGN-landing-pipeline.md section 5.1). Beside the declared classes it runs the drift
layer by RULE, not by a query over the diff: every class of every test target whose name ends `DriftTests` or
`RatchetTests`, and the classes build_targets.json adds under `preflight.drift_stage` because they pin a file under
another name (`buildgraph.Graph.drift_stage`, the one function), read from each built assembly's own listing
(`Host.listing`), so a class the branch adds is in it and an unmeasured class runs. A census ratchet (a pinned count of
throw arms, name comparisons, unrooted qualified names, catalogued members) is not named for the code it counts, so a query
by the diff's files missed it and 23 gates (11.3 gate-hours) went red on one only after the whole population; by rule
nothing misses it. The classes the stage leaves out (`buildgraph.DRIFT_STAGE_EXCLUDED`) are printed by name.
THE COMPILE-THROUGH CLASSES. When the diff changes a path the Conformance target READS that is not a suite
case's own file (`reaching_paths`: the compiler, the runtime its programs run on, the harness, the build; everything but the
program differential's `case` class in build_targets.json), it also runs every Conformance class the
built assembly LISTS, less the two suite theories (`gate_differential.CARRIED_THEORY`), whose cases the conversion
oracle's digests cover. Those classes compile programs held in their own source (ExternalRepositoryResolutionTests, the
NIST differential, the version matrix, ...), so no drift index names them for the code they reach: PB6912 step 4b went
READY on the oracle, its targeted tests and this preflight, and its first whole gate was RED on REPO-11. The listing is
the population's one authority (`Host.listing`, the gate's own), so a class the branch adds is in it.

It ends with ONE verdict line, `=== PREFLIGHT: GREEN|RED|NOT RUN ... ===`, naming each red class: exit 0, 1 or 2. Before
it, a red run prints each FAILED case as `preflight: red case <assembly>::<case>` and each red no case accounts for as
`preflight: red, no case: <reason>` (RED_CASE, RED_CASELESS), the READY stamp's reading of its red. A run
whose failed cases are all unjudged (`NOT RUN [host-exhausted]` or `NOT RUN [unobserved]`, the gate's own verdicts and
words for them) is no verdict either way: run it again. It is a targeted-test helper, not a gate mode (gate.py's ONE SHAPE
audit allows one gate shape): it records nothing and carries nothing into a gate. An empty declaration is exit 2, never
GREEN. To re-record what the change legitimately moved, follow the table in DESIGN-test-build-ci.md section 3.3.
"""
from __future__ import annotations

import concurrent.futures
import subprocess
import sys
import tempfile
import time
from collections.abc import Callable, Iterable
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
import buildgraph  # noqa: E402
import gate_differential  # noqa: E402
from gate_host import Host, host_env  # noqa: E402
from gate_legs import TRUNCATION, host_judgement, listed_class, observed, read_preflight  # noqa: E402
from gate_verdict import NOT_RUN_CAUSES, unjudged_named, unobserved_named  # noqa: E402
from probe import check_of  # noqa: E402  (THE one spelling of a check: a red case's line)
from test_population import PopulationError  # noqa: E402
from pipeline.capacity import hold_check  # noqa: E402  (THE entry of a standalone whole-population check: BelowNormal, a check slot)
from standard_streams import ensure_utf8  # noqa: E402

#: A target's host: (assembly, its environment, the directory its trx and log go to) -> the host's exit code. The default is
#: the gate's own `Host.run_host`; the self-test plants one.
Runner = Callable[[str, dict[str, str], Path], int]

PREFIX = "preflight-"
#: The lines a red run prints before its verdict: each FAILED case in the probe's spelling of a check (`check_of`), and
#: each red reason no failed case accounts for (`PreflightReading.caseless`). The READY stamp's base control asks each red
#: case at the branch's merge base and decides nothing on a caseless red (scripts/orchestrator/ready.py).
RED_CASE, RED_CASELESS = "preflight: red case ", "preflight: red, no case: "

def diff_paths(base: str = "origin/main") -> list[str]:
    """The repo-relative paths the committed head changes against its merge base with `base`."""
    merge_base = subprocess.run(["git", "merge-base", "HEAD", base], cwd=REPO, capture_output=True, text=True, check=True).stdout.strip()
    out = subprocess.run(["git", "diff", "--name-only", merge_base, "HEAD"], cwd=REPO, capture_output=True, text=True, check=True).stdout
    return [line for line in out.splitlines() if line]


#: The assembly whose compile-through classes a change it reads runs, and the program differential's class of an input
#: whose effect is only the files a suite case names (build_targets.json `differential`), which no compile-through class
#: reads: the one class that does not trigger them (the runtime, the harness and the build reach every
#: program those classes run, and the oracle's digests leave the runtime out).
COMPILE_ASSEMBLY = gate_differential.ASSEMBLY
CASE_CLASS = "case"


def reaching_paths(paths: list[str], target: buildgraph.TestTarget) -> list[str]:
    """The `paths` `target` reads whose program differential class is not `case`: the compiler, the runtime, the harness,
    the build, and every other input a compile-through class may read."""
    diff = target.differential
    if diff is None:
        raise buildgraph.GraphError(f"{target.name} has no differential classification (scripts/build_targets.json)")
    return [p for p in paths if target.matches(p) and diff.class_of(p) != CASE_CLASS]


#: Compile-through classes whose cases are the IN-PROCESS JUDGEMENT OF THE WHOLE SUITE (`JudgedSuite`: a compile and a run
#: of every suite test, each partition its share), the work the two carried theories do, so the oracle's digests cover them
#: as they cover the theories. Each with why; a partition `<name>_P<n>` is its class's.
SUITE_JUDGEMENT = {
    "WiseOwl.Cobol.Tests.Conformance.BothRunnersVerdictDriftTests":
        "judges every suite test in process to compare run.py's replay with it (JudgedSuite, the suite theories' own work): "
        "8,208 of 21,102 s of class time on PB6912 step 4b's run, its partitions the run's longest cases (kb/Work PB6936)",
}


def compile_through(listed: Iterable[str]) -> tuple[tuple[str, ...], list[str]]:
    """THE COMPILE-THROUGH CLASSES (module doc): (every class of the Conformance listing `listed` but the suite's partition
    classes, whose every case is one of the two carried theories, and the SUITE_JUDGEMENT classes; those left, once each
    as 'Class (why)'). A class holding a carried theory's case AND another case cannot be selected by class (the retry
    names whole classes), so it raises PopulationError naming it, never a silent skip of the other case; so does a listing
    with no other class."""
    theory: set[str] = set()
    other: set[str] = set()
    for name in listed:
        (theory if gate_differential.CARRIED_THEORY.match(name) else other).add(listed_class(name))
    if mixed := sorted(theory & other):
        raise PopulationError(f"class(es) {', '.join(mixed)} hold a carried suite theory and another case: the "
                              "compile-through selection names whole classes (scripts/preflight.py compile_through)")
    judged = {c for c in other if buildgraph.PARTITION_SUFFIX.sub("", c) in SUITE_JUDGEMENT}
    if not other - judged:
        raise PopulationError(f"the {COMPILE_ASSEMBLY} listing names no class outside the suite theories")
    left = sorted({f"{(c := buildgraph.PARTITION_SUFFIX.sub('', j)).rsplit('.', 1)[-1]} ({SUITE_JUDGEMENT[c]})" for j in judged})
    return tuple(sorted(other - judged)), left


def gate_listing(asm: str) -> Iterable[str]:
    """`asm`'s listed cases, by the gate's own listing of its built assembly (`Host.listing`)."""
    return Host().listing(asm, lambda **kw: kw)[0]


def stage_lister(say: Callable[[str], None], graph: buildgraph.Graph, compiler: bool,
                 listing: Callable[[str], Iterable[str]] = gate_listing) -> Callable[[], dict[str, tuple[str, ...]]]:
    """After the build: the drift stage of every test target (`Graph.drift_stage` over each built assembly's listing)
    and, when `compiler`, the COMPILE_ASSEMBLY's compile-through classes; what each leaves to the gate is said by name.
    An assembly that cannot be listed raises PopulationError: RED, never a stage that silently ran less."""
    def listed() -> dict[str, tuple[str, ...]]:
        assemblies = sorted(graph.by_assembly())
        with concurrent.futures.ThreadPoolExecutor(len(assemblies)) as pool:
            names = dict(zip(assemblies, pool.map(lambda a: list(listing(a)), assemblies)))
        stage, left = graph.drift_stage({a: {listed_class(n) for n in ns} for a, ns in names.items()})
        say(f"preflight: the drift stage, {sum(map(len, stage.values()))} class(es): "
            + "; ".join(f"{a} {len(c)}" for a, c in stage.items()) + "; left to the gate: " + ("; ".join(left) or "none"))
        if not compiler:
            return stage
        classes, left = compile_through(names[COMPILE_ASSEMBLY])
        say("preflight: compile-through classes left to the gate: " + ("; ".join(left) or "none"))
        return merged(stage, {COMPILE_ASSEMBLY: classes})
    return listed


def merged(declared: dict[str, tuple[str, ...]], extra: dict[str, tuple[str, ...]]) -> dict[str, tuple[str, ...]]:
    """`declared` with `extra`'s classes added per assembly, each once."""
    out = {a: tuple(c) for a, c in declared.items()}
    for asm, classes in extra.items():
        out[asm] = tuple(sorted(set(out.get(asm, ())) | set(classes)))
    return out


def retry_file(results: Path, asm: str, classes: tuple[str, ...]) -> Path:
    """The file the gate hands the host to run exactly `classes` (`Legs.preflight`): each class and the truncation mark."""
    path = results / f"{PREFIX}{asm}.txt"
    path.write_text("".join(f"{c}.{TRUNCATION}\n" for c in classes), encoding="utf-8", newline="\n")
    return path


def gate_runner(asm: str, env: dict[str, str], results: Path) -> int:
    """The gate's host on `asm`'s built dll, in no gate slot (this is not a gate; `main` holds a check slot)."""
    return Host().run_host(asm, results, env, lambda **kw: kw, f"{PREFIX}{asm}", lambda line: None)


def gate_build() -> bool:
    return Host().build(lambda **kw: kw)


def preflight(declared: dict[str, tuple[str, ...]], results: Path, runner: Runner = gate_runner,
              build: Callable[[], bool] = gate_build,
              after_build: Callable[[], dict[str, tuple[str, ...]]] | None = None,
              say: Callable[[str], None] = print) -> tuple[int, str]:
    """(exit code, verdict line) over `declared`: assembly -> its classes. 2 when nothing is declared, 1 when red, 2
    when no case is red and a failed case is unjudged (the gate's NOT RUN [host-exhausted] or [unobserved]), each named.
    `after_build`: more classes read from the built assemblies (the compile-through listing); a listing
    that fails is RED. Each host's wall time is said (`say`)."""
    if not declared:
        return 2, "=== PREFLIGHT: NOT RUN - build_targets.json declares no preflight class: the read is broken ==="
    if not build():
        return 1, "=== PREFLIGHT: RED - the build failed (run `dotnet build WiseOwl.Cobol.Gate.slnf` and read its errors) ==="
    pinned = declared   # the targets file's own classes, before the listed ones join them (`observed`)
    if after_build is not None:
        started = time.monotonic()
        try:
            extra = after_build()
        except PopulationError as e:
            return 1, f"=== PREFLIGHT: RED - the compile-through classes could not be listed: {e} ==="
        say("preflight: listed classes (the drift stage, kb/Work PB7078; compile-through, kb/Work PB6936): "
            + "; ".join(f"{a} {len(c)}" for a, c in extra.items()) + f", listed in {time.monotonic() - started:.0f} s")
        declared = merged(declared, extra)

    def one(asm: str) -> int:
        classes = declared[asm]
        env = host_env(None, buildgraph.observation_log(results, asm), retry_file(results, asm, classes))
        started = time.monotonic()
        rc = runner(asm, env, results)
        say(f"preflight: {asm}: {len(classes)} class(es), host {time.monotonic() - started:.0f} s (exit {rc})")
        return rc

    with concurrent.futures.ThreadPoolExecutor(len(declared)) as pool:
        got = {a: pool.submit(one, a) for a in declared}
        rcs = {a: f.result() for a, f in got.items()}
    # every host is read by the gate's table over the run's one judgement of its red hosts, as the gate's preflight is
    judged, _ = host_judgement(results, [f"{PREFIX}{a}" for a in declared if rcs[a] != 0])
    reads = {a: read_preflight(a, declared[a], results / f"{PREFIX}{a}.trx", rcs[a] != 0, False, f"{PREFIX}{a}.log",
                               judged) for a in declared}
    total = sum(len(c) for c in declared.values())
    reds = [r for a in declared for r in reads[a].reds]
    red_classes = [c for a in declared for c in reads[a].red_classes]
    unjudged = {a: reads[a].unjudged for a in declared if reads[a].unjudged}
    unobserved = {a: reads[a].unobserved for a in declared if reads[a].unobserved}
    apart = ([unjudged_named(judged, unjudged)] if unjudged else []) + ([unobserved_named(unobserved)] if unobserved else [])
    for a in declared:
        for case in reads[a].failed:
            say(f"{RED_CASE}{check_of(a, case)}")
        for red in reads[a].caseless:
            say(f"{RED_CASELESS}{red}")
    if reds:
        seen = observed(reads, pinned)
        return 1, (f"=== PREFLIGHT: RED - {len(red_classes)} of {total} class(es) red: "
                   + (", ".join(red_classes) or "none named") + " - " + "; ".join(reds)
                   + (f" - observed: {seen}" if seen else "")
                   + "".join(f"; {w}" for w in apart) + f" (logs in {results}) ===")
    if apart:
        cause = NOT_RUN_CAUSES["host-exhausted" if unjudged else "unobserved"].verdict
        return 2, (f"=== PREFLIGHT: {cause} - " + "; ".join(apart) + f": no verdict, red or green; run it again (logs in "
                   f"{results}) ===")
    return 0, (f"=== PREFLIGHT: GREEN - {total} class(es) of {len(declared)} target(s) passed (the declared ones"
               + (" and the listed ones: the drift stage, and the compile-through classes when the change reaches them"
                  if after_build is not None else "") + ") ===")


def main(argv: list[str]) -> int:
    if argv:
        print(__doc__)
        return 2
    slot = hold_check(f"preflight {REPO}", say=lambda line: print(line, flush=True))
    try:
        return run_preflight()
    finally:
        if slot is not None:
            slot.release()


def run_preflight() -> int:
    """The preflight of this worktree's committed head (module doc), its verdict line printed -> its exit code."""
    results = Path(tempfile.mkdtemp(prefix="preflight-"))
    graph = buildgraph.load_targets()
    paths = diff_paths()
    compiler = reaching_paths(paths, graph.by_assembly()[COMPILE_ASSEMBLY])
    print(f"preflight: {len(compiler)} changed file(s) the {COMPILE_ASSEMBLY} target reads beyond a suite case's own"
          + (f" ({compiler[0]}{' ...' if len(compiler) > 1 else ''}): its classes outside the two "
             "suite theories run (kb/Work PB6936)" if compiler else ": no compile-through class runs"))
    rc, line = preflight(graph.preflight(), results, after_build=stage_lister(print, graph, bool(compiler)))
    print(line)
    return rc


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
