#!/usr/bin/env python3
"""Bring the suite's measured records up to date after its cases changed: the step a tool that edits case headers ends
with, so the tree it leaves passes `generate.py --check` with no hand step (kb/Work PB7511).

    python conformance-suite/harness/bring_current.py --scratch DIR [--cobol EXE] [--jobs N] [--dry-run]
    python conformance-suite/harness/bring_current.py --scratch DIR --version "3.3-dev r5825" [--edition E]... [--tests N] [--again]

A case's header or program is an input of two measured records, and changing it (a band widened by `lineage_reads.py
widen --apply`, a witness placed or replaced by `place_witnesses.py`) leaves both out of date:

1. THE STATUS READINGS (`critical_status.py`, DESIGN-conformance-suite.md section 3.3): each portable test that declares a
   file holds, per edition it runs at, the digest of its inputs. An edition where a test has no current reading, where an
   entry names a test the population no longer holds, or whose entries another reading made, is read again by
   `status_reads.py --edition E --record` (WiseOwl's build, `--cobol`). A reading that says the run unit goes on past a
   critical status is a finding about the test, not a stale record: it is left for `generate.py --check` to report.
2. THE SECOND COMPILER'S VERDICTS (`measurements.py`, section 5), on EVERY version the record's header names, the release the
   record is of being one of them. What is owed is `measurements.owed_runs`, which `generate.py --check` refuses the tree
   for: a verdict that is missing, is of another program than the test's, or disagrees with the profile. A recorded verdict
   names the program it is of, so nothing else is measured, whatever a merge, a rebase or a header edit touched, and a
   run that is interrupted or repeated measures only what is left. The suites are generated to `DIR/suites`, each version
   runs the tests it owes at each edition (`run.py --population --test ...`; on Windows inside WSL), all of them at the same
   time within one budget of `--jobs`, and `measurements.record` writes them together. It also drops what left a
   population and carries each cleared test's verdict into the baseline.

THE INSTALLS (`installed`). Each version runs on a build of its own, found by what it says of itself: the `cobc` on the path, one
under each `--install PREFIX`, and one under each folder of `~/opt`. `cobc --version` names a release, and of a development
line only the line, so the folder of such a build names its revision (`~/opt/gnucobol-3.3-dev-r5825`). A version with
no build here stops the tool before it measures anything.

ANOTHER VERSION joins the record by `--version V`, which measures every test V has no verdict of at each edition of the record (or
at each `--edition`), whole or in parts: `--tests N` measures the next N, and an interrupted run goes on where it stopped.
`--again` measures the tests that have a verdict too. The header then names V, and it is brought current with the others.
A new failure in a bucket already judged for its test arrives judged; the rest are `measurements.py judge`'s.

It ends with `generate.py --check`'s verdict, its exit status this script's. What it does not bring current is printed
by that check: a portability judgement (`clear.py`) and a failure WiseOwl or GnuCOBOL shows are decisions, not records.
"""
from __future__ import annotations

import argparse
import os
import pathlib
import re
import shlex
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from typing import Any, Callable, Hashable, Mapping, TypeVar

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
#: Where a build of its own is looked for, in the shell that runs it.
OPT = "$HOME/opt"
K = TypeVar("K", bound=Hashable)


# ── the status readings ──────────────────────────────────────────────────────────────────────────────────────────────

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


# ── the second compiler's builds ─────────────────────────────────────────────────────────────────────────────────────

def wsl_path(path: pathlib.Path) -> str:
    """A Windows path as WSL mounts it (`E:/x` is `/mnt/e/x`)."""
    p = path.resolve()
    return f"/mnt/{p.drive[0].lower()}{p.as_posix()[2:]}"


def shell(script: str) -> subprocess.CompletedProcess[bytes]:
    """Run `script` where the second compiler is: in bash, on Windows inside WSL. It goes in on standard input: a run names each
    test, and Windows ends a command line at 32,767 characters."""
    return subprocess.run(["wsl", "-e", "bash", "-s"] if os.name == "nt" else ["bash", "-s"], input=script.encode("utf-8"),
                          capture_output=True, env={**os.environ, "MSYS_NO_PATHCONV": "1"})


def is_version(line: str, version: str) -> bool:
    """Whether `cobc --version`'s first line is of `version`: a release by its whole number, a development line by its major and
    minor number, for the compiler prints no revision."""
    said = re.search(r"\d+\.\d+(?:\.\d+)?", line)
    name = re.split(r"(?:-early)?-dev", version, maxsplit=1)[0]
    return bool(said) and ("-dev" in version) == ("dev" in line) and (
        said.group() == name or "-dev" in version and said.group().split(".")[:2] == name.split("."))


def build_of(version: str, builds: list[tuple[str, str]]) -> str | None:
    """The prefix, of `builds` (`(prefix, version line)`, the empty prefix being the `cobc` on the path), of the first that is
    `version`, or None: the line says so (`is_version`) and, for a development line, the prefix's folder names its revision."""
    revision = version.partition(" ")[2]
    return next((prefix for prefix, line in builds if is_version(line, version)
                 and (not revision or revision in re.split(r"[^0-9A-Za-z]+", prefix.rstrip("/").rpartition("/")[2]))), None)


def installed(prefixes: list[str]) -> list[tuple[str, str]]:
    """Every build of the second compiler here, as `build_of` reads them: under each of `prefixes` (`~` is the home of the shell
    that runs it), on the path, and under each folder of `~/opt`."""
    named = " ".join(shlex.quote(p) for p in prefixes)
    r = shell(f'for at in {named} "" {OPT}/*/; do at="${{at/#\\~/$HOME}}"; at="${{at%/}}"\n'
              '  if [ -n "$at" ]; then cobc="$at/bin/cobc"; else cobc=cobc; fi\n'
              '  command -v "$cobc" > /dev/null || continue\n'
              '  printf "%s\\t%s\\n" "$at" "$(LD_LIBRARY_PATH="${at:+$at/lib}" "$cobc" --version | head -1)"\ndone\n')
    return [(prefix, line) for prefix, tab, line in (x.partition("\t") for x in r.stdout.decode("utf-8", "replace").splitlines()) if tab]


def second_compiler_run(suites: pathlib.Path, version: str, edition: str, tests: set[str], out: pathlib.Path, jobs: int,
                        build: str) -> pathlib.Path:
    """The run of `tests` at `edition` from the generated `suites` on the build under the prefix `build` (`installed`): its
    results.json, copied to `out`. `version` is another version than the record's own, or empty (`run.py --version`). On
    Windows the run is in a directory of WSL's own temporary space."""
    out.mkdir(parents=True, exist_ok=True)
    results = out / f"{SECOND}-{re.sub(r'[^0-9A-Za-z.-]+', '-', version or 'own')}-{edition}.json"
    results.unlink(missing_ok=True)   # an earlier run's results are never read as this one's
    at = wsl_path if os.name == "nt" else (lambda p: str(p.resolve()))
    run_args = ["python3", "conformance-suite/harness/run.py", "--compiler", SECOND, "--editions", edition, "--population",
                "--suites", at(suites), "--jobs", str(jobs), *(["--version", version] if version else []),
                *(a for t in sorted(tests) for a in ("--test", t))]
    # a prefix of its own holds the compiler and the run-time library its programs load
    chosen = f"export LD_LIBRARY_PATH={shlex.quote(build + '/lib')}; cobc={shlex.quote(build + '/bin/cobc')}; " if build else "cobc=cobc; "
    r = shell(f"set -e; {chosen}cd {shlex.quote(at(REPO))}; work=$(mktemp -d); "
              f"{shlex.join(run_args)} --set cobc=\"$cobc\" --out \"$work\" >&2 < /dev/null || true; "
              f"cp \"$work/results.json\" {shlex.quote(at(results))}")
    if r.returncode != 0 or not results.is_file():
        raise SystemExit(f"{TOOL}: the {SECOND} run {f'of {version} ' if version else ''}at {edition} wrote no results ({r.returncode}): "
                         f"{r.stderr.decode('utf-8', 'replace').strip()[-2000:]}")
    return results


# ── what runs ────────────────────────────────────────────────────────────────────────────────────────────────────────

def first_measurement(raw: dict[str, Any], programs: Mapping[str, Mapping[str, str]], owed: Mapping[tuple[str, str], Mapping[str, str]],
                      version: str, editions: list[str], limit: int | None = None,
                      again: bool = False) -> dict[tuple[str, str], set[str]]:
    """What `--version` runs, `{(version, edition): tests}`: at each of `editions` the tests of the population (`programs`) that
    `version` (as `measurements.bodies` names it) has no verdict of or owes a run (every one when `again`), at most `limit` in
    all, in the order of the editions and of the ids. Another version is measured on the tests the record holds."""
    held = {(v, e): body["verdicts"] for v, e, body in measurements.bodies(raw)}
    out: dict[tuple[str, str], set[str]] = {}
    for e in editions:
        due = owed.get((version, e), {})
        tests = [t for t in sorted(programs[e]) if (again or t in due or t not in held.get((version, e), {}))
                 and (not version or t in held.get(("", e), {}))]
        if limit is not None:
            tests = tests[:limit - sum(map(len, out.values()))]
        if tests:
            out[version, e] = set(tests)
    return out


def side_by_side(work: Mapping[K, int], jobs: int, run: Callable[[K, int], Any]) -> dict[K, Any]:
    """`{key: run(key, its share of the jobs)}`: the runs share no output, so they run at the same time within one budget of `jobs`,
    each with a share in proportion to its `work`, so that they end together. Every run ends before a failure of any is raised."""
    if not work:
        return {}
    total = sum(work.values())
    with ThreadPoolExecutor(max_workers=len(work)) as pool:
        futures = {key: pool.submit(run, key, max(1, jobs * n // total)) for key, n in work.items()}
    return {key: f.result() for key, f in futures.items()}


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--scratch", type=pathlib.Path, required=True, help="a directory for the generated suites and the runs")
    ap.add_argument("--cobol", help="WiseOwl's cobol command for the status readings (default: this tree's Debug build)")
    ap.add_argument("--jobs", type=int, default=8)
    ap.add_argument("--install", action="append", default=[], metavar="PREFIX",
                    help="a prefix a version of the second compiler is installed under, looked in first (repeatable)")
    ap.add_argument("--version", help="measure this version of the second compiler whole, whether or not the record names it yet: a "
                                      "release (`3.3.0`) or a development line with its revision (`3.3-dev r5751`)")
    ap.add_argument("--edition", action="append", help="with --version: an edition to measure (repeatable; default: every edition of the record)")
    ap.add_argument("--tests", type=int, metavar="N", help="with --version: measure the next N tests only")
    ap.add_argument("--again", action="store_true", help="with --version: measure the tests that have a verdict too")
    ap.add_argument("--dry-run", action="store_true", help="say what is out of date and do nothing")
    a = ap.parse_args(argv)
    if a.version is None and (a.edition or a.tests is not None or a.again):
        ap.error("--edition, --tests and --again narrow or widen what --version measures")
    # its own lines and the in-process generator's interleave with the subprocesses' in the order they happen
    sys.stdout.reconfigure(line_buffering=True)
    inputs, _ = generate.repository_inputs()
    reader = generate.Reader(generate.SUITE, inputs)
    reader.read_tree()
    readings = stale_readings(reader.cases, list(inputs.editions))
    print(f"{TOOL}: status readings out of date at {readings or 'no edition'}")
    if not a.dry_run:
        side_by_side(dict.fromkeys(readings, 1), a.jobs, lambda e, jobs: subprocess.run(
            [sys.executable, str(HERE / "status_reads.py"), "--edition", e, "--record", "--jobs", str(jobs),
             *(["--cobol", a.cobol] if a.cobol else [])], check=True))
    suites = a.scratch / "suites"
    _, reader = generate.generate(generate.SUITE, inputs, [], None if a.dry_run else suites, echo=False, report=False)
    if reader.refusals and not a.dry_run:
        raise SystemExit(f"{TOOL}: generate.py refuses the tree, so no suite can be run: see generate.py --check")
    if other := sorted(set(reader.owed) - {SECOND}):
        raise SystemExit(f"{TOOL}: no runner here for {', '.join(other)}: measure it with run.py --compiler and record it")
    raw = measurements.readable(SUITE, SECOND)
    owed = reader.owed.get(SECOND, {})
    if a.version is None:
        runs = {key: set(tests) for key, tests in owed.items()}
    else:
        version = "" if a.version == measurements.named(raw, "") else a.version
        editions = a.edition or list(raw["editions"])
        if version and not measurements.VERSION_NAME.match(version):
            ap.error(f"{version!r} names no one build: `3.3.0`, or `3.3-dev r5751`")
        if unknown := sorted(set(editions) - set(raw["editions"] if version else reader.programs)):
            ap.error(f"the record holds no edition {', '.join(unknown)}")
        runs = first_measurement(raw, reader.programs, owed, version, editions, a.tests, a.again)
    for (version, edition), tests in sorted(runs.items()):
        print(f"{TOOL}: {SECOND} {measurements.named(raw, version)} at {edition}: {len(tests)} test(s) to run")
    if not runs:
        print(f"{TOOL}: {SECOND}: no run owed")
    if a.dry_run:
        return 0
    builds = installed(a.install) if runs else []
    found = {v: build_of(measurements.named(raw, v), builds) for v, _ in runs}
    if missing := sorted(measurements.named(raw, v) for v, prefix in found.items() if prefix is None):
        raise SystemExit(f"{TOOL}: no build of {SECOND} {', '.join(missing)} here, so nothing was measured: install it under ~/opt or "
                         f"name its prefix (--install; conformance-suite/README.md, 'A second compiler's verdict'). Found: "
                         + ("; ".join(f"{prefix or 'cobc on the path'}: {line}" for prefix, line in builds) or "none"))
    ran = side_by_side({key: len(tests) for key, tests in runs.items()}, a.jobs, lambda key, jobs: second_compiler_run(
        suites, *key, runs[key], a.scratch / "runs", jobs, found[key[0]] or ""))
    try:
        measurements.record(SUITE, SECOND, {key: [results] for key, results in ran.items()},
                            {e: set(tests) for e, tests in reader.programs.items()}, generate.suite_ids(reader.cases, list(reader.programs)))
    except ValueError as e:
        raise SystemExit(f"{TOOL}: {e}")
    raw = measurements.readable(SUITE, SECOND)
    for version, edition in sorted(ran):
        print(measurements.recorded_line(raw, SECOND, version, edition))
    return subprocess.run([sys.executable, str(HERE / "generate.py"), "--check"]).returncode


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
