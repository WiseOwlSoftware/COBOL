#!/usr/bin/env python3
"""Measure the suite on another version of the second compiler, beside the one the record is of (measurements.py, THE OTHER
VERSIONS; DESIGN-conformance-suite.md section 5).

    python conformance-suite/harness/measure_version.py --version "3.3-dev r5751" --install "~/opt/gnucobol-3.3-dev" \\
        --scratch DIR [--edition 2002]... [--tests N] [--jobs N] [--again] [--dry-run]

`--install` is the prefix the version is installed under (its `bin/cobc` and `lib/`), as the shell that runs it sees it: on
Windows inside WSL. The run covers the tests of each edition the version has no result for, so an interrupted run goes on where
it stopped, `--tests N` measures the next N of them (a part of a minute or two), and a run after new tests landed measures those.
`--again` measures every test. Each edition is recorded when its run ends (`measurements.py record --as`): a failure in a bucket
already judged for its test arrives with its cause and links, and the rest are `unclassified`, judged by `measurements.py judge`.
"""
from __future__ import annotations

import argparse
import pathlib
import re
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import bring_current  # noqa: E402  (its runner, and the path of standard_streams)
import generate  # noqa: E402
import measurements  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

TOOL = "measure_version"


def wanted(raw: dict, version: str, editions: list[str], limit: int | None, again: bool) -> dict[str, list[str]]:
    """`{edition: the tests to run}`: the tests the record holds at each edition and `version` has no result for (every one
    when `again`), at most `limit` in all, in the order of the editions and of the ids."""
    out: dict[str, list[str]] = {}
    for e in editions:
        done = set() if again else set(raw[measurements.VERSIONS].get(version, {}).get(e, {"verdicts": {}})["verdicts"])
        tests = sorted(set(raw["editions"][e]["verdicts"]) - done)
        if limit is not None:
            tests = tests[:limit - sum(map(len, out.values()))]
        if tests:
            out[e] = tests
    return out


def is_version(line: str, version: str) -> bool:
    """Whether `cobc --version`'s first line is of `version`: a release by its whole number, a development line by its major and
    minor number, for the compiler prints no revision."""
    said = re.search(r"\d+\.\d+(?:\.\d+)?", line)
    name = re.split(r"(?:-early)?-dev", version, maxsplit=1)[0]
    return bool(said) and ("-dev" in version) == ("dev" in line) and (
        said.group() == name or "-dev" in version and said.group().split(".")[:2] == name.split("."))


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--version", required=True, help="the build: a release (`3.3.0`) or a development line with its revision (`3.3-dev r5751`)")
    ap.add_argument("--install", required=True, help="the prefix it is installed under")
    ap.add_argument("--scratch", type=pathlib.Path, required=True, help="a directory for the generated suites and the runs")
    ap.add_argument("--edition", action="append", help="an edition to measure (repeatable; default: every edition of the record)")
    ap.add_argument("--tests", type=int, metavar="N", help="measure the next N tests only")
    ap.add_argument("--jobs", type=int, default=6)
    ap.add_argument("--again", action="store_true", help="measure tests that have a result too")
    ap.add_argument("--dry-run", action="store_true", help="say how many tests each edition's run would cover, and do nothing")
    a = ap.parse_args(argv)
    sys.stdout.reconfigure(line_buffering=True)
    if not measurements.VERSION_NAME.match(a.version):
        ap.error(f"{a.version!r} names no one build: `3.3.0`, or `3.3-dev r5751`")
    raw = measurements.readable(generate.SUITE, bring_current.SECOND)
    if unknown := sorted(set(a.edition or ()) - set(raw["editions"])):
        ap.error(f"the record holds no edition {', '.join(unknown)}")
    todo = wanted(raw, a.version, a.edition or list(raw["editions"]), a.tests, a.again)
    print(f"{TOOL}: {a.version}: " + ("; ".join(f"{e}: {len(t)} test(s)" for e, t in todo.items()) or "every test has a result"))
    if a.dry_run or not todo:
        return 0
    inputs, _ = generate.repository_inputs()
    suites = a.scratch / "suites"
    _, made = generate.generate(generate.SUITE, inputs, [], suites, echo=False, report=False)
    if made.refusals:
        raise SystemExit(f"{TOOL}: generate.py refuses the tree, so no suite can be run: see generate.py --check")
    for edition, tests in todo.items():
        results, line = bring_current.second_compiler_run(suites, edition, set(tests), a.scratch / "runs", a.jobs, a.install,
                                                           a.version)
        if not is_version(line, a.version):
            raise SystemExit(f"{TOOL}: {a.install} is {line!r}, not {a.version}: nothing recorded")
        subprocess.run([sys.executable, str(HERE / "measurements.py"), "record", "--compiler", bring_current.SECOND, "--edition", edition,
                        "--as", a.version, str(results)], check=True)
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
