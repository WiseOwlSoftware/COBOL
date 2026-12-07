#!/usr/bin/env python3
"""preflight.py - THE GATE'S PREFLIGHT, RUN BEFORE `READY` (kb/Work PB6889; DESIGN-test-build-ci.md section 3.14.15).

    python scripts/preflight.py             # build first (`dotnet build WiseOwl.Cobol.sln -c Debug`), then this

The classes scripts/build_targets.json declares per test target as `preflight` (buildgraph `Graph.preflight`, the one
source; there is no list here) are the cases whose red means a derived or pinned file is stale: an emitted-C# snapshot, the
architecture-edges pin, the runtime ABI pin. The gate runs them first and ends RED in seconds when one is red; an
implementer who reports READY without running them pays a whole gate and a fix round (PB6889: 4 of 6 branches on
2026-12-07). This runs exactly those classes, per target project, with `dotnet test --no-build --filter`, concurrently, and
ends with ONE verdict line, `=== PREFLIGHT: GREEN|RED ... ===`, naming each red class. It is a targeted-test helper, not a
gate mode (gate.py's ONE SHAPE audit allows one gate shape): it records nothing and carries nothing into a gate.

A class is RED when one of its cases failed, when a target's host ended red with no failed case, or when a declared class
ran no case (a stale declaration). An empty declaration is exit 2, never GREEN. WISEOWL_COBOL_UPDATE_SNAPSHOTS is removed
from the environment of the hosts: a re-recording run passes every snapshot case and proves nothing. To re-record a snapshot
the change legitimately moved, set it yourself on a `dotnet test --filter` run of EmittedCSharpSnapshotTests, after the
oracle or a test proved the IL identical.
"""
from __future__ import annotations

import concurrent.futures
import os
import subprocess
import sys
import tempfile
from collections.abc import Callable
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
import buildgraph  # noqa: E402
from gate_legs import in_classes  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402
from test_population import UnreadableTrx, read_trx, red_cases, scrubbed_env  # noqa: E402

#: The one variable that makes a snapshot test re-record instead of compare (EmittedCSharpSnapshotTests).
UPDATE_SNAPSHOTS = "WISEOWL_COBOL_UPDATE_SNAPSHOTS"

#: A target's runner: (project, filter, trx path) -> the host's exit code. Planted by the self-test.
Runner = Callable[[str, str, Path], int]


def filter_of(classes: tuple[str, ...]) -> str:
    """The `dotnet test --filter` expression selecting every case of the classes: `FullyQualifiedName~<class>.` (the
    trailing dot ends the class name, so `SmokeTests` never selects `SmokeTestsMore`)."""
    return "|".join(f"FullyQualifiedName~{c}." for c in classes)


def dotnet_runner(project: str, filt: str, trx: Path) -> int:
    """One target's host: the filter guard first (every term names a real test: scripts/filter_population.py, the filtered-run
    audit's rule), then `dotnet test --no-build`, both in the hosts' scrubbed environment less the snapshot re-record switch.
    Output goes to the trx's `.log`."""
    env = scrubbed_env({k: v for k, v in os.environ.items() if k != UPDATE_SNAPSHOTS})
    with trx.with_suffix(".log").open("w", encoding="utf-8", newline="\n") as out:
        guard = subprocess.run([sys.executable, str(REPO / "scripts" / "filter_population.py"), "--filter", filt,
                                "--filtered", project], stdout=out, stderr=subprocess.STDOUT, env=env, cwd=REPO).returncode
        if guard != 0:
            return guard
        return subprocess.run(["dotnet", "test", str(REPO / project), "--no-build", "--filter", filt, "--logger",
                               f"trx;LogFileName={trx.name}", "--results-directory", str(trx.parent)],
                              stdout=out, stderr=subprocess.STDOUT, env=env, cwd=REPO).returncode


def run_target(assembly: str, project: str, classes: tuple[str, ...], results: Path, runner: Runner) -> list[str]:
    """The red findings of one target, empty when its declared classes ran and passed."""
    trx = results / f"preflight-{assembly}.trx"
    rc = runner(project, filter_of(classes), trx)
    if not trx.is_file():
        return [f"{assembly}: no trx (host exit {rc}; see {trx.with_suffix('.log')}): the build is missing or the host crashed"]
    try:
        ran = read_trx(trx).definitions
        failed = sorted(red_cases([trx]))
    except UnreadableTrx as e:
        return [f"{assembly}: its trx cannot be read ({e})"]
    red: list[str] = []
    for c in classes:
        bad = [n for n in failed if in_classes(n, (c,))]
        if bad:
            red.append(f"{c} ({len(bad)} failed case(s), first {bad[0]})")
        elif not any(in_classes(n, (c,)) for n in ran):
            red.append(f"{c} (ran no case: build_targets.json declares a class this project does not run)")
    if rc != 0 and not red:
        red.append(f"{assembly}: its host ended red (exit {rc}) with no failed case ({trx.with_suffix('.log')})")
    return red


def preflight(declared: dict[str, tuple[str, tuple[str, ...]]], results: Path, runner: Runner = dotnet_runner) -> tuple[int, str]:
    """(exit code, verdict line) over `declared`: assembly -> (project, classes). 2 when nothing is declared."""
    if not declared:
        return 2, "=== PREFLIGHT: NOT RUN - build_targets.json declares no preflight class: the read is broken ==="
    with concurrent.futures.ThreadPoolExecutor(len(declared)) as pool:
        futures = {a: pool.submit(run_target, a, p, c, results, runner) for a, (p, c) in declared.items()}
        reds = {a: f.result() for a, f in futures.items()}
    classes = sum(len(c) for _, c in declared.values())
    red = [r for a in declared for r in reds[a]]
    if red:
        return 1, (f"=== PREFLIGHT: RED - {len(red)} of {classes} declared class(es) red: " + "; ".join(red)
                   + f" (logs in {results}) ===")
    return 0, f"=== PREFLIGHT: GREEN - {classes} declared class(es) of {len(declared)} target(s) passed ==="


def declared_from_targets() -> dict[str, tuple[str, tuple[str, ...]]]:
    """Each declaring target's (project, classes), read through buildgraph's one `Graph.preflight`."""
    graph = buildgraph.load_targets()
    by_assembly = {t.assembly: t.project for t in graph.tests().values()}
    return {asm: (by_assembly[asm], classes) for asm, classes in graph.preflight().items()}


def main(argv: list[str]) -> int:
    if argv:
        print(__doc__)
        return 2
    results = Path(tempfile.mkdtemp(prefix="preflight-"))
    rc, line = preflight(declared_from_targets(), results)
    print(line)
    return rc


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
