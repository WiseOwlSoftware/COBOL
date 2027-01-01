#!/usr/bin/env python3
"""keyed_store_kills.py: the keyed store's long kill run, in slices that add up.

    python scripts/keyed_store_kills.py run --tests <output directory> --results <directory> --log mapped|written [--minutes 10]
    python scripts/keyed_store_kills.py total --results <directory> [--kills 10000]
    python scripts/keyed_store_kills.py --self-test

The design asks for 10 000 kills on each system with each form of the store's log. `run` kills processes for about
`--minutes` (it ends the batch it is in) with seeds that no earlier slice of the same engine, system and form of the log
has used, and appends one line for every batch to <results>/<system>-<log>.jsonl. Run it again until `total` says that
there are enough. A line holds the digest of the runtime whose processes were killed; `total` adds up the lines of each
file's newest engine alone, and the two files of one system have to be of the same engine.

Every second batch has one writer, every other three, some of which are killed while the others go on. On Linux copy the
tests' output directory to a file system of Linux first, and set TMPDIR to one.
Exit codes: 0 nothing wrong (and, for `total`, enough kills), 1 something wrong or too few, 2 the run itself failed."""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import platform
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

from process_job import ProcessJob
from standard_streams import ensure_utf8  # this directory's: UTF-8 standard streams, called first in __main__

ASSEMBLY = "WiseOwl.Cobol.Tests.Unit.dll"
RUNTIME = "WiseOwl.Cobol.Runtime.dll"
LOGS = ("mapped", "written")
ROUNDS = 10
#: The scenarios of a batch, as (seeds, writers). One writer has five kinds of scenario for a seed, several have two.
BATCHES = ((6, 1), (8, 3))
SUMMARY = re.compile(
    r"^(?P<scenarios>\d+) scenarios of \d+ rounds and \d+ writer\(s\), (?P<kills>\d+) kills and (?P<again>\d+) more in "
    r"the recovery after one, (?P<statements>\d+) statements .*, (?P<wrong>\d+) scenarios wrong\s*$", re.M)


def read(path: Path) -> list[dict]:
    if not path.exists():
        return []
    return [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line]


def run_batch(tests: Path, log: str, seed: int, number: int) -> dict:
    seeds, writers = BATCHES[number % len(BATCHES)]
    env = dict(os.environ, DOTNET_gcServer="0")
    env.pop("WISEOWL_COBOL_STORE_LOG", None)
    if log == "written":
        env["WISEOWL_COBOL_STORE_LOG"] = "WRITTEN"
    command = [shutil.which("dotnet") or "dotnet", str(tests / ASSEMBLY),
               "proof", "kill", "all", str(seed), str(seeds), str(ROUNDS), str(writers)]
    with tempfile.TemporaryFile() as out:
        with ProcessJob.start(command, env=env, stdout=out, stderr=subprocess.STDOUT) as job:
            code = job.wait(1800)
        out.seek(0)
        text = out.read().decode("utf-8", "replace")
    found = SUMMARY.search(text)
    if found is None or code not in (0, 1):
        raise RuntimeError(f"{' '.join(command)}\nexit code {code}, no summary:\n{text[-3000:]}")
    counts = {name: int(value) for name, value in found.groupdict().items()}
    return {"seed": seed, "seeds": seeds, "writers": writers, **counts,
            "texts": [line for line in text.splitlines() if line.startswith("== ")]}


def run(tests: Path, results: Path, log: str, minutes: float, first: int) -> int:
    engine = hashlib.sha256((tests / RUNTIME).read_bytes()).hexdigest()[:16]
    system = platform.system().lower()
    results.mkdir(parents=True, exist_ok=True)
    path = results / f"{system}-{log}.jsonl"
    earlier = [line for line in read(path) if line["engine"] == engine]
    seed = max((line["seed"] + line["seeds"] for line in earlier), default=first)
    until, number, wrong = time.monotonic() + minutes * 60, len(earlier), 0
    while True:
        done = {"engine": engine, **run_batch(tests, log, seed, number)}
        with path.open("a", encoding="utf-8", newline="\n") as file:
            file.write(json.dumps(done) + "\n")
        print(f"seeds {seed} to {seed + done['seeds'] - 1}, {done['writers']} writer(s): {done['kills']} kills and "
              f"{done['again']} in a recovery, {done['wrong']} wrong", flush=True)
        for text in done["texts"]:
            print(text, flush=True)
        seed, number, wrong = seed + done["seeds"], number + 1, wrong + done["wrong"]
        if time.monotonic() >= until:
            return 1 if wrong else 0


def total(results: Path, wanted: int) -> int:
    enough, engines = True, {}
    for path in sorted(results.glob("*-*.jsonl")):
        lines = read(path)
        if not lines:
            continue
        engine = lines[-1]["engine"]
        lines = [line for line in lines if line["engine"] == engine]
        kills, again, wrong, statements = (sum(line[name] for line in lines)
                                           for name in ("kills", "again", "wrong", "statements"))
        verdict = "WRONG" if wrong else "enough" if kills >= wanted else f"{wanted - kills} to go"
        enough &= verdict == "enough"
        system = path.stem.rsplit("-", 1)[0]
        if engines.setdefault(system, engine) != engine:
            verdict += f"; not the engine of the other form of the log ({engines[system]})"
            enough = False
        print(f"{path.stem}, engine {engine}: {kills} kills and {again} in a recovery, {statements} statements "
              f"acknowledged, {wrong} scenarios wrong: {verdict}")
    for system in engines:
        for log in LOGS:
            if not read(results / f"{system}-{log}.jsonl"):
                print(f"{system}-{log}: nothing yet")
                enough = False
    return 0 if enough and engines else 1


def self_test() -> int:
    found = SUMMARY.search(
        "50 scenarios of 10 rounds and 1 writer(s), 479 kills and 408 more in the recovery after one, 81725 statements "
        "acknowledged by the killed, 54 there without an acknowledgement, 5 scenarios wrong\r\n")
    assert found and found.groupdict() == {"scenarios": "50", "kills": "479", "again": "408", "statements": "81725",
                                           "wrong": "5"}
    line = {"engine": "a", "seed": 1, "seeds": 6, "kills": 60, "again": 5, "wrong": 0, "statements": 9}
    with tempfile.TemporaryDirectory() as directory:
        results = Path(directory)

        def says(mapped: list[dict], written: list[dict]) -> int:
            for log, lines in (("mapped", mapped), ("written", written)):
                (results / f"linux-{log}.jsonl").write_text("".join(json.dumps(each) + "\n" for each in lines),
                                                            encoding="utf-8", newline="\n")
            return total(results, 100)

        other = dict(line, engine="b")
        assert total(results, 100) == 1, "no results are not enough"
        assert says([line], [line, line]) == 1, "60 of 100"
        assert says([line, line], [line, line]) == 0, "two slices add up"
        assert says([line, line], []) == 1, "the other form of the log is asked for too"
        assert says([line, other], [other, other]) == 1, "another engine starts from nothing"
        assert says([line, line], [other, other]) == 1, "both forms of the log have to be of one engine"
        assert says([line, line, dict(line, wrong=1)], [line, line]) == 1, "no kills make good a wrong scenario"
    print("keyed_store_kills self-test: ok")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--self-test", action="store_true")
    commands = parser.add_subparsers(dest="command")
    one = commands.add_parser("run")
    one.add_argument("--tests", type=Path, required=True, help="the output directory of WiseOwl.Cobol.Tests.Unit")
    one.add_argument("--results", type=Path, required=True)
    one.add_argument("--log", choices=LOGS, required=True)
    one.add_argument("--minutes", type=float, default=10)
    one.add_argument("--first", type=int, default=10_000, help="the first seed of an engine's first slice")
    sums = commands.add_parser("total")
    sums.add_argument("--results", type=Path, required=True)
    sums.add_argument("--kills", type=int, default=10_000)
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    if args.command == "run":
        try:
            return run(args.tests, args.results, args.log, args.minutes, args.first)
        except (RuntimeError, OSError, subprocess.TimeoutExpired) as error:
            print(error, file=sys.stderr)
            return 2
    if args.command == "total":
        return total(args.results, args.kills)
    parser.print_usage()
    return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
