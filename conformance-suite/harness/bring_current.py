#!/usr/bin/env python3
"""Bring the suite's measured records up to date after its cases changed: the step a tool that edits case headers ends
with, so the tree it leaves passes `generate.py --check` with no hand step (kb/Work PB7511).

    python conformance-suite/harness/bring_current.py --scratch DIR [--cobol EXE] [--jobs N] [--since COMMIT] [--dry-run]

A case's header or program is an input of two measured records, and changing it (a band widened by `lineage_reads.py
widen --apply`, a witness placed or replaced by `place_witnesses.py`) leaves both out of date:

1. THE STATUS READINGS (`critical_status.py`, DESIGN-conformance-suite.md section 3.3): each portable test that declares a
   file holds, per edition it runs at, the digest of its inputs. An edition where a test has no current reading, where an
   entry names a test the population no longer holds, or whose entries another reading made, is read again by
   `status_reads.py --edition E --record` (WiseOwl's build, `--cobol`). A reading that says the run unit goes on past a
   critical status is a finding about the test, not a stale record: it is left for `generate.py --check` to report.
2. THE SECOND COMPILER'S VERDICTS (`measurements.py`, section 5): each test of a complete edition's population needs
   GnuCOBOL's verdict, and a recorded verdict is of the program it ran, with no digest of it, so a case the working tree
   changes against HEAD (`changed_tests`: run this before committing what the caller wrote, or after a merge with
   `--since` the commit before it) is measured again. The suites
   are generated to `DIR/suites`, those tests are run under GnuCOBOL
   (`run.py --compiler gnucobol --population --test ...`; on Windows inside WSL, where `cobc` is installed by
   scripts/wsl/setup-wsl.sh), and `measurements.py record` writes them; an edition with only entries for tests that left
   the population is recorded from an empty run, which drops them (and their baseline entries).

It ends with `generate.py --check`'s verdict, its exit status this script's. What it does not bring current is printed
by that check: a portability judgement (`clear.py`) and a failure WiseOwl or GnuCOBOL shows are decisions, not records.
"""
from __future__ import annotations

import argparse
import json
import os
import pathlib
import shlex
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from typing import Any, Callable

HERE = pathlib.Path(__file__).resolve().parent
SUITE = HERE.parent
REPO = SUITE.parent
sys.path.insert(0, str(HERE))
sys.path.append(str(REPO / "scripts"))
from standard_streams import ensure_utf8  # noqa: E402

import config  # noqa: E402
import critical_status  # noqa: E402
import generate  # noqa: E402
import measurements  # noqa: E402

TOOL = "bring_current"
#: The compiler whose verdicts `run.py` measures under the second compiler's adapter.
SECOND = "gnucobol"


def stale_readings(cases: list[Any], editions: list[str], root: pathlib.Path = SUITE) -> list[str]:
    """The editions whose status-reading record `status_reads.py --record` must write again: one with no record, an entry
    another reading made, a test of the population with no entry or one whose inputs changed, or an entry for a test the
    population no longer holds (`critical_status.check_tree`'s staleness, without its findings about the tests)."""
    records, _ = config.load_editions(root / critical_status.DIRECTORY, root)
    records = records or {}
    current, out = critical_status.reading(), []
    for edition in editions:
        pop = critical_status.population(cases, edition)
        entries = records.get(edition)
        if entries is None:
            if pop:
                out.append(edition)
            continue
        if (any(not isinstance(e, dict) or e.get("reading") != current for e in entries.values())
                or set(entries) - {c.test_id for c in pop}
                or any((e := entries.get(c.test_id)) is None or e.get("inputs") != critical_status.case_inputs(root, c)
                       for c in pop)):
            out.append(edition)
    return out


def unmeasured(measured: Any, populations: dict[str, set[str]], changed: set[str] = frozenset()) -> dict[str, dict[str, set[str]]]:
    """`{compiler: {edition: tests}}`: per compiler that records every verdict, the tests of each complete edition's
    population with no verdict (`measurements.unrecorded_verdicts`) or whose case the working tree `changed` (a verdict
    is of a program, and a recorded one names no digest of it, so a placed or rewritten case is measured again), and an
    empty set for an edition whose only fault is entries for tests that left it (`measurements.stale_records`): what each
    edition's run must cover."""
    out: dict[str, dict[str, set[str]]] = {}
    for compiler, (raw, _) in measured.items():
        if compiler in measurements.FAILURES_ONLY:
            continue
        for edition, body in ((raw or {}).get("editions") or {}).items():
            if edition not in populations:
                continue
            missing = populations[edition] - set(body["verdicts"]) if body.get(measurements.COMPLETE) else set()
            missing |= populations[edition] & set(changed) & set(body["verdicts"])
            if missing or set(body["verdicts"]) - populations[edition]:
                out.setdefault(compiler, {})[edition] = missing
    return out


def changed_tests(cases: list[Any], root: pathlib.Path = REPO, since: str = "HEAD") -> set[str]:
    """The ids of the tests whose program or expected output the working tree changes or adds against the commit `since`:
    the cases this run's caller just wrote (against HEAD) or merged (against the commit before the merge), whose recorded
    verdicts are of the programs they replaced."""
    dirty: set[str] = set()
    for listing in (["diff", "--name-only", "--no-renames", "-z", since], ["ls-files", "--others", "--exclude-standard", "-z"]):
        r = subprocess.run(["git", "-C", str(root), "--no-optional-locks", *listing, "--", "conformance-suite/cases"],
                           capture_output=True, text=True, encoding="utf-8")
        if r.returncode != 0:
            raise SystemExit(f"{TOOL}: git {listing[0]} failed, so no changed case can be told: {r.stderr.strip()}")
        dirty |= {pathlib.PurePosixPath(item).with_suffix("").as_posix() for item in r.stdout.split("\0") if item}
    return {c.test_id for c in cases if pathlib.PurePosixPath("conformance-suite", c.path.as_posix()).with_suffix("").as_posix() in dirty}


def wsl_path(path: pathlib.Path) -> str:
    """A Windows path as WSL mounts it (`E:/x` is `/mnt/e/x`)."""
    p = path.resolve()
    return f"/mnt/{p.drive[0].lower()}{p.as_posix()[2:]}"


def second_compiler_run(suites: pathlib.Path, edition: str, tests: set[str], out: pathlib.Path, jobs: int,
                        install: str = "", version: str = "") -> tuple[pathlib.Path, str]:
    """GnuCOBOL's run of `tests` at `edition` from the generated `suites`: its results.json (copied to `out`) and its
    version line. On Windows the run is inside WSL, in a directory of WSL's own temporary space. `install` is the prefix of
    another version of it than the one on the path (`~` is the home of the shell that runs it), and `version` its name."""
    out.mkdir(parents=True, exist_ok=True)
    results = out / f"{SECOND}-{edition}.json"
    windows = os.name == "nt"
    at = wsl_path if windows else (lambda p: str(p.resolve()))
    run_args = ["python3", "conformance-suite/harness/run.py", "--compiler", SECOND, "--editions", edition, "--population",
                "--suites", at(suites), "--jobs", str(jobs), *(["--version", version] if version else [])] + [a for t in sorted(tests) for a in ("--test", t)]
    # a prefix of its own holds the compiler and the run-time library its programs load
    chosen = (f"at={shlex.quote(install)}; at=\"${{at/#\\~/$HOME}}\"; export LD_LIBRARY_PATH=\"$at/lib\"; cobc=\"$at/bin/cobc\"; "
              if install else "cobc=cobc; ")
    script = (f"set -e; {chosen}cd {shlex.quote(at(REPO))}; work=$(mktemp -d); "
              f"{shlex.join(run_args)} --set cobc=\"$cobc\" --out \"$work\" >&2 < /dev/null || true; "
              f"cp \"$work/results.json\" {shlex.quote(at(results))}; \"$cobc\" --version | head -1")
    # The script goes in on standard input: a run names each test, and Windows ends a command line at 32,767 characters.
    cmd = (["wsl", "-e", "bash", "-s"] if windows else ["bash", "-s"])
    env = {**os.environ, "MSYS_NO_PATHCONV": "1"}
    r = subprocess.run(cmd, input=script.encode("utf-8"), capture_output=True, env=env)
    if r.returncode != 0 or not results.is_file():
        raise SystemExit(f"{TOOL}: the {SECOND} run at {edition} wrote no results ({r.returncode}): "
                         f"{r.stderr.decode('utf-8', 'replace').strip()[-2000:]}")
    return results, r.stdout.decode("utf-8", "replace").strip().splitlines()[-1]


def side_by_side(editions: list[str], jobs: int, run: Callable[[str, int], Any]) -> dict[str, Any]:
    """`{edition: run(edition, its share of the jobs)}`: the editions' runs share no output, so they run at the same time
    within one budget of `jobs`. Every run ends before a failure of any is raised."""
    if not editions:
        return {}
    with ThreadPoolExecutor(max_workers=len(editions)) as pool:
        futures = {e: pool.submit(run, e, max(1, jobs // len(editions))) for e in editions}
    return {e: f.result() for e, f in futures.items()}


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--scratch", type=pathlib.Path, required=True, help="a directory for the generated suites and the runs")
    ap.add_argument("--cobol", help="WiseOwl's cobol command for the status readings (default: this tree's Debug build)")
    ap.add_argument("--jobs", type=int, default=8)
    ap.add_argument("--since", default="HEAD", metavar="COMMIT",
                    help="measure again the cases changed since this commit (default HEAD; after a merge, the commit before it)")
    ap.add_argument("--dry-run", action="store_true", help="say what is out of date and do nothing")
    a = ap.parse_args(argv)
    # its own lines and the in-process generator's interleave with the subprocesses' in the order they happen
    sys.stdout.reconfigure(line_buffering=True)
    inputs, _ = generate.repository_inputs()
    reader = generate.Reader(generate.SUITE, inputs)
    reader.read_tree()
    editions = list(inputs.editions)
    readings = stale_readings(reader.cases, editions)
    print(f"{TOOL}: status readings out of date at {readings or 'no edition'}")
    if not a.dry_run:
        side_by_side(readings, a.jobs, lambda e, jobs: subprocess.run(
            [sys.executable, str(HERE / "status_reads.py"), "--edition", e, "--record", "--jobs", str(jobs),
             *(["--cobol", a.cobol] if a.cobol else [])], check=True))
    measured = measurements.load_all(SUITE)
    owed = unmeasured(measured, measurements.populations(reader.cases, inputs.schema), changed_tests(reader.cases, since=a.since))
    for compiler, by in owed.items():
        print(f"{TOOL}: {compiler} verdicts owed: " + "; ".join(f"{e}: {len(t)} test(s)" for e, t in sorted(by.items())))
    if a.dry_run:
        return 0
    if other := sorted(set(owed) - {SECOND}):
        raise SystemExit(f"{TOOL}: no runner here for {', '.join(other)}: measure it with run.py --compiler and record it")
    if owed:
        suites = a.scratch / "suites"
        _, made = generate.generate(generate.SUITE, inputs, [], suites, echo=False, report=False)
        if made.refusals:
            raise SystemExit(f"{TOOL}: generate.py refuses the tree, so no suite can be run: see generate.py --check")
        by_edition = owed.get(SECOND, {})
        ran = side_by_side(sorted(e for e, tests in by_edition.items() if tests), a.jobs, lambda e, jobs: second_compiler_run(
            suites, e, by_edition[e], a.scratch / "runs", jobs))
        for edition in sorted(by_edition):   # one at a time: every edition's record shares record.json
            if edition in ran:
                results, version = ran[edition]
            else:
                results = a.scratch / "runs" / f"{SECOND}-{edition}-empty.json"
                results.parent.mkdir(parents=True, exist_ok=True)
                results.write_text(json.dumps({"tests": []}) + "\n", encoding="utf-8", newline="\n")
                version = json.loads((SUITE / measurements.DIRECTORY / SECOND / "record.json").read_text(encoding="utf-8"))["version"]
            subprocess.run([sys.executable, str(HERE / "measurements.py"), "record", "--compiler", SECOND, "--edition", edition,
                            "--version", version, "--replaced", str(results)], check=True)
    return subprocess.run([sys.executable, str(HERE / "generate.py"), "--check"]).returncode


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
