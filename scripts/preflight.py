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
It ends with ONE verdict line, `=== PREFLIGHT: GREEN|RED ... ===`, naming each red class. It is a targeted-test helper, not a
gate mode (gate.py's ONE SHAPE audit allows one gate shape): it records nothing and carries nothing into a gate. An empty
declaration is exit 2, never GREEN. To re-record what the change legitimately moved, follow the table in
DESIGN-test-build-ci.md section 3.3.
"""
from __future__ import annotations

import concurrent.futures
import sys
import tempfile
from collections.abc import Callable
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
import buildgraph  # noqa: E402
from gate_host import Host, host_env  # noqa: E402
from gate_legs import TRUNCATION, read_preflight  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

#: A target's host: (assembly, its environment, the directory its trx and log go to) -> the host's exit code. The default is
#: the gate's own `Host.run_host`; the self-test plants one.
Runner = Callable[[str, dict[str, str], Path], int]

PREFIX = "preflight-"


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
              build: Callable[[], bool] = gate_build) -> tuple[int, str]:
    """(exit code, verdict line) over `declared`: assembly -> its classes. 2 when nothing is declared, 1 when red."""
    if not declared:
        return 2, "=== PREFLIGHT: NOT RUN - build_targets.json declares no preflight class: the read is broken ==="
    if not build():
        return 1, "=== PREFLIGHT: RED - the build failed (run `dotnet build WiseOwl.Cobol.Gate.slnf` and read its errors) ==="

    def one(asm: str) -> tuple[list[str], list[str]]:
        classes = declared[asm]
        env = host_env(None, buildgraph.observation_log(results, asm), retry_file(results, asm, classes))
        rc = runner(asm, env, results)
        read = read_preflight(asm, classes, results / f"{PREFIX}{asm}.trx", rc != 0, False, f"{PREFIX}{asm}.log")
        return read.reds, read.red_classes

    with concurrent.futures.ThreadPoolExecutor(len(declared)) as pool:
        got = {a: pool.submit(one, a) for a in declared}
        reads = {a: f.result() for a, f in got.items()}
    total = sum(len(c) for c in declared.values())
    reds = [r for a in declared for r in reads[a][0]]
    red_classes = [c for a in declared for c in reads[a][1]]
    if reds:
        return 1, (f"=== PREFLIGHT: RED - {len(red_classes)} of {total} declared class(es) red: "
                   + (", ".join(red_classes) or "none named") + " - " + "; ".join(reds) + f" (logs in {results}) ===")
    return 0, f"=== PREFLIGHT: GREEN - {total} declared class(es) of {len(declared)} target(s) passed ==="


def main(argv: list[str]) -> int:
    if argv:
        print(__doc__)
        return 2
    results = Path(tempfile.mkdtemp(prefix="preflight-"))
    rc, line = preflight(buildgraph.load_targets().preflight(), results)
    print(line)
    return rc


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
