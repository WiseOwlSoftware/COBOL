#!/usr/bin/env python3
"""preflight.py - THE GATE'S PREFLIGHT, RUN BEFORE `READY` (kb/Work PB6889; DESIGN-test-build-ci.md section 3.14.15).

    python scripts/preflight.py             # builds the gate's solution filter itself, then runs the classes

The classes scripts/build_targets.json declares per test target as `preflight` (buildgraph `Graph.preflight`, the one
source; there is no list here) are the cases whose red means a derived or pinned file is stale: an emitted-C# snapshot, the
architecture-edges pin, the runtime ABI pin, the listing schema. The gate runs them first and ends RED in seconds when one
is red; an implementer who reports READY without running them pays a whole gate and a fix round (PB6889: 4 of 6 branches on
2026-12-07). This runs them the way the gate does, so the two cannot disagree:
  * it BUILDS first (`Host.build`, the gate's incremental build), so the verdict is of the tree as it is now, never of
    binaries an earlier edit left; run it LAST, on the committed head;
  * each declaring assembly's host is the gate's own (`Host.run_host`: `dotnet test <built dll>`, the classes handed as the
    retry file the gate hands, `gate_legs.TRUNCATION`), in the gate's one host environment (`gate_host.host_env`, which
    drops every WISEOWL_COBOL_* variable, so a caller's WISEOWL_COBOL_UPDATE_* switch can never turn a snapshot or schema
    comparison into a re-record that passes);
  * a host's trx is read by the gate's own RED rules (`gate_legs.read_preflight`).
THE DRIFT CLASSES THAT GOVERN THE DIFF (kb/Work PB6922). Beside the declared classes it runs every drift class that governs a
file the branch changes against its merge base with origin/main (`drift_rules.governed`, the per-file query: the tests that
name the file and the tree-wide sweeps that scan it), each by its measured weight (tests/_shared/test-weights.json) at most
GOVERNED_CLASS_WEIGHT_S, less GOVERNED_EXCLUDED. A census ratchet (a pinned count of throw arms, name comparisons, unrooted
qualified names, catalogued members) is not named for the code it counts, so a targeted filter chosen by topic never picks
it: PB6912's three checkpoints of 2026-12-08 each went RED at the gate on one (ThrowArmRatchet, CobolNameFold,
EmitTreeShape, EmittedGlobalName, NameTableOwnership, RuntimeMemberNames), a whole gate and a fix round each. The heavy
classes it leaves to the gate are printed by name.
THE COMPILE-THROUGH CLASSES (kb/Work PB6936). When the diff changes a path the Conformance target READS that is not a suite
case's own file (`reaching_paths`: the compiler, the runtime its programs run on, the harness, the build; everything but the
program differential's `case` class in build_targets.json), it also runs every Conformance class the
built assembly LISTS, less the two suite theories (`gate_differential.CARRIED_THEORY`), whose cases the conversion
oracle's digests cover. Those classes compile programs held in their own source (ExternalRepositoryResolutionTests, the
NIST differential, the version matrix, ...), so no drift index names them for the code they reach: PB6912 step 4b went
READY on the oracle, its targeted tests and this preflight, and its first whole gate was RED on REPO-11. The listing is
the population's one authority (`Host.listing`, the gate's own), so a class the branch adds is in it.

It ends with ONE verdict line, `=== PREFLIGHT: GREEN|RED ... ===`, naming each red class. It is a targeted-test helper, not a
gate mode (gate.py's ONE SHAPE audit allows one gate shape): it records nothing and carries nothing into a gate. An empty
declaration is exit 2, never GREEN. To re-record what the change legitimately moved, follow the table in
DESIGN-test-build-ci.md section 3.3.
"""
from __future__ import annotations

import concurrent.futures
import json
import re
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
from gate_legs import TRUNCATION, read_preflight  # noqa: E402
from test_population import PopulationError  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

#: A target's host: (assembly, its environment, the directory its trx and log go to) -> the host's exit code. The default is
#: the gate's own `Host.run_host`; the self-test plants one.
Runner = Callable[[str, dict[str, str], Path], int]

PREFIX = "preflight-"

#: The heaviest drift class the diff's run takes, by its measured weight (2026-12-08: of the 201 classes governing PB6912's
#: step-4a diff, 200 weigh at most this, summing to about 600 s of class time, run in parallel across the four hosts).
GOVERNED_CLASS_WEIGHT_S = 100.0
#: Governing classes the diff's run leaves to the gate, each with why.
GOVERNED_EXCLUDED = {
    "WiseOwl.Cobol.Tests.RepoDrift.AnalyzerBuildsOnceDriftTests":
        "a Release build of the runtime in a copy of the tree: minutes, and it hangs under host load (kb/Work PB6641)",
}


def diff_paths(base: str = "origin/main") -> list[str]:
    """The repo-relative paths the committed head changes against its merge base with `base`."""
    merge_base = subprocess.run(["git", "merge-base", "HEAD", base], cwd=REPO, capture_output=True, text=True, check=True).stdout.strip()
    out = subprocess.run(["git", "diff", "--name-only", merge_base, "HEAD"], cwd=REPO, capture_output=True, text=True, check=True).stdout
    return [line for line in out.splitlines() if line]


def governed(classes: set[str], weights: dict[str, dict[str, float]],
             source_of: Callable[[str], tuple[str, str] | None]) -> tuple[dict[str, tuple[str, ...]], list[str]]:
    """(assembly -> the governing classes to run, the ones left to the gate as 'Class (why)'). `classes` are the short class
    names drift_rules.governed returns. Each is placed by the weights file: every row whose short name is the class's own,
    in every assembly that holds one (two projects may each hold a class of one name), or one of its partitions
    (`<name>_P<n>`, a class split into slots, each its own measured row). A class with no row has no measurement yet (a
    new class, or one never timed): `source_of` places it from the drift index's own row, its project and the namespace
    its file declares, and it runs. Only a class neither places is left, by name."""
    partition = {name: re.compile(re.escape(name) + r"_P\d+$") for name in classes}
    run: dict[str, set[str]] = {}
    left: list[str] = []
    for name in sorted(classes):
        rows = [(asm, fq, seconds) for asm, measured in weights.items() for fq, seconds in measured.items()
                if (short := fq.rsplit(".", 1)[-1]) == name or partition[name].match(short)]
        if not rows and (placed := source_of(name)) is not None:
            asm, namespace = placed
            rows = [(asm, f"{namespace}.{name}", 0.0)]
        if not rows:
            left.append(f"{name} (no weights row and no source file places it: run it by hand if its rule applies)")
        for asm, fq, seconds in rows:
            if fq in GOVERNED_EXCLUDED:
                left.append(f"{name} ({GOVERNED_EXCLUDED[fq]})")
            elif seconds > GOVERNED_CLASS_WEIGHT_S:
                left.append(f"{fq.rsplit('.', 1)[-1]} ({seconds:.0f} s, over {GOVERNED_CLASS_WEIGHT_S:.0f})")
            else:
                run.setdefault(asm, set()).add(fq)
    return {a: tuple(sorted(c)) for a, c in sorted(run.items())}, left


#: A test project directory; its last dotted segment is the assembly key the gate's hosts use (WiseOwl.Cobol.Tests.Unit -> Unit).
TEST_PROJECT = re.compile(r"^tests/WiseOwl\.Cobol\.Tests\.([A-Za-z]+)/")
NAMESPACE = re.compile(r"^namespace\s+([\w.]+)\s*[;{]", re.MULTILINE)


def source_placer(rows: list[dict]) -> Callable[[str], tuple[str, str] | None]:
    """name -> (assembly, namespace) from the drift index's row for the class: the test project its file sits in and the
    namespace the file declares, when the file declares a class of exactly that name."""
    files = {c: r["file"] for r in rows for c in r["classes"]}

    def place(name: str) -> tuple[str, str] | None:
        rel = files.get(name)
        project = TEST_PROJECT.match(rel or "")
        if rel is None or project is None:
            return None
        text = (REPO / rel).read_text(encoding="utf-8")
        namespace = NAMESPACE.search(text)
        if namespace is None or not re.search(r"\bclass\s+" + re.escape(name) + r"\b", text):
            return None
        return project.group(1), namespace.group(1)
    return place


#: The assembly whose compile-through classes a change it reads runs, and the program differential's class of an input
#: whose effect is only the files a suite case names (build_targets.json `differential`), which no compile-through class
#: reads: the one class that does not trigger them (review R1-1: the runtime, the harness and the build reach every
#: program those classes run, and the oracle's digests leave the runtime out).
COMPILE_ASSEMBLY = gate_differential.ASSEMBLY
CASE_CLASS = "case"


def reaching_paths(paths: list[str], target: buildgraph.TestTarget) -> list[str]:
    """The `paths` `target` reads whose program differential class is not `case`: the compiler, the runtime, the harness,
    the build, and every other input a compile-through class may read (kb/Work PB6936 review R1-1)."""
    diff = target.differential
    if diff is None:
        raise buildgraph.GraphError(f"{target.name} has no differential classification (scripts/build_targets.json)")
    return [p for p in paths if target.matches(p) and diff.class_of(p) != CASE_CLASS]


def listed_class(name: str) -> str:
    """The class of a listed display name (`<namespace>.<class>.<method>(...)`, a long one cut short with the mark)."""
    return name.split("(", 1)[0].removesuffix(TRUNCATION).rsplit(".", 1)[0]


#: Compile-through classes whose cases are the IN-PROCESS JUDGEMENT OF THE WHOLE SUITE (`JudgedSuite`: a compile and a run
#: of every suite test, each partition its share), the work the two carried theories do, so the oracle's digests cover them
#: as they cover the theories. Each with why; a partition `<name>_P<n>` is its class's.
SUITE_JUDGEMENT = {
    "WiseOwl.Cobol.Tests.Conformance.BothRunnersVerdictDriftTests":
        "judges every suite test in process to compare run.py's replay with it (JudgedSuite, the suite theories' own work): "
        "8,208 of 21,102 s of class time on PB6912 step 4b's run, its partitions the run's longest cases (kb/Work PB6936)",
}
PARTITION = re.compile(r"_P\d+$")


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
    judged = {c for c in other if PARTITION.sub("", c) in SUITE_JUDGEMENT}
    if not other - judged:
        raise PopulationError(f"the {COMPILE_ASSEMBLY} listing names no class outside the suite theories")
    left = sorted({f"{(c := PARTITION.sub('', j)).rsplit('.', 1)[-1]} ({SUITE_JUDGEMENT[c]})" for j in judged})
    return tuple(sorted(other - judged)), left


def compile_lister(say: Callable[[str], None], asm: str = COMPILE_ASSEMBLY) -> Callable[[], dict[str, tuple[str, ...]]]:
    """After the build: `asm`'s compile-through classes, from the gate's own listing of its built assembly; the classes it
    leaves to the gate are said by name."""
    def listed() -> dict[str, tuple[str, ...]]:
        classes, left = compile_through(Host().listing(asm, lambda **kw: kw)[0])
        say("preflight: compile-through classes left to the gate: " + ("; ".join(left) or "none"))
        return {asm: classes}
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
    """The gate's host on `asm`'s built dll, no slot (this is not a gate)."""
    return Host().run_host(asm, results, env, lambda **kw: kw, f"{PREFIX}{asm}", lambda line: None)


def gate_build() -> bool:
    return Host().build(lambda **kw: kw)


def preflight(declared: dict[str, tuple[str, ...]], results: Path, runner: Runner = gate_runner,
              build: Callable[[], bool] = gate_build,
              after_build: Callable[[], dict[str, tuple[str, ...]]] | None = None,
              say: Callable[[str], None] = print) -> tuple[int, str]:
    """(exit code, verdict line) over `declared`: assembly -> its classes. 2 when nothing is declared, 1 when red.
    `after_build`: more classes read from the built assemblies (the compile-through listing, kb/Work PB6936); a listing
    that fails is RED. Each host's wall time is said (`say`)."""
    if not declared:
        return 2, "=== PREFLIGHT: NOT RUN - build_targets.json declares no preflight class: the read is broken ==="
    if not build():
        return 1, "=== PREFLIGHT: RED - the build failed (run `dotnet build WiseOwl.Cobol.Gate.slnf` and read its errors) ==="
    if after_build is not None:
        started = time.monotonic()
        try:
            extra = after_build()
        except PopulationError as e:
            return 1, f"=== PREFLIGHT: RED - the compile-through classes could not be listed: {e} ==="
        say("preflight: compile-through classes (kb/Work PB6936): "
            + "; ".join(f"{a} {len(c)}" for a, c in extra.items()) + f", listed in {time.monotonic() - started:.0f} s")
        declared = merged(declared, extra)

    def one(asm: str) -> tuple[list[str], list[str]]:
        classes = declared[asm]
        env = host_env(None, buildgraph.observation_log(results, asm), retry_file(results, asm, classes))
        started = time.monotonic()
        rc = runner(asm, env, results)
        say(f"preflight: {asm}: {len(classes)} class(es), host {time.monotonic() - started:.0f} s (exit {rc})")
        read = read_preflight(asm, classes, results / f"{PREFIX}{asm}.trx", rc != 0, False, f"{PREFIX}{asm}.log")
        return read.reds, read.red_classes

    with concurrent.futures.ThreadPoolExecutor(len(declared)) as pool:
        got = {a: pool.submit(one, a) for a in declared}
        reads = {a: f.result() for a, f in got.items()}
    total = sum(len(c) for c in declared.values())
    reds = [r for a in declared for r in reads[a][0]]
    red_classes = [c for a in declared for c in reads[a][1]]
    if reds:
        return 1, (f"=== PREFLIGHT: RED - {len(red_classes)} of {total} class(es) red: "
                   + (", ".join(red_classes) or "none named") + " - " + "; ".join(reds) + f" (logs in {results}) ===")
    return 0, (f"=== PREFLIGHT: GREEN - {total} class(es) of {len(declared)} target(s) passed (the declared ones, the drift "
               "classes governing the diff" + (" and the compile-through classes" if after_build is not None else "") + ") ===")


def main(argv: list[str]) -> int:
    if argv:
        print(__doc__)
        return 2
    results = Path(tempfile.mkdtemp(prefix="preflight-"))
    declared = buildgraph.load_targets().preflight()
    sys.path.insert(0, str(REPO / "scripts" / "spec"))
    import drift_rules  # noqa: PLC0415  (scripts/spec: the drift-rule index, the one per-file query)
    weights = json.loads((REPO / "tests" / "_shared" / "test-weights.json").read_text(encoding="utf-8"))
    paths = diff_paths()
    rows = drift_rules.index()
    extra, left = governed(drift_rules.governed(rows, paths), weights["assemblies"], source_placer(rows))
    count = sum(len(c) for c in extra.values())
    print(f"preflight: {count} drift class(es) govern the {len(paths)} file(s) this branch's COMMITTED head changes "
          "(uncommitted edits are not read: commit first); left to the gate: "
          + ("; ".join(left) or "none"))
    compiler = reaching_paths(paths, buildgraph.load_targets().by_assembly()[COMPILE_ASSEMBLY])
    print(f"preflight: {len(compiler)} changed file(s) the {COMPILE_ASSEMBLY} target reads beyond a suite case's own"
          + (f" ({compiler[0]}{' ...' if len(compiler) > 1 else ''}): its classes outside the two "
             "suite theories run (kb/Work PB6936)" if compiler else ": no compile-through class runs"))
    rc, line = preflight(merged(declared, extra), results, after_build=compile_lister(print) if compiler else None)
    print(line)
    return rc


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
