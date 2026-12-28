#!/usr/bin/env python3
"""run_probe.py — THE ONE WAY an agent runs a COBOL probe program: in a NEW directory, outside every git tree, deleting
nothing.

    python scripts/orchestrator/run_probe.py --root <absolute run root> --std <85|2002|2014|2023>
        (--exe <cobol.exe> | --tree <checkout> [--configuration Debug|Release])
        [--with [<place>=]<file> ...] [--stdin <file>] [--expect <file.out>] [--compile-only] [--timeout 120]
        [--source-format fixed|free] <program.cob> [-- <compiler args>]

--root          an absolute directory OUTSIDE every git working tree (created when absent), written LITERALLY by the
                caller (a scratch directory of the caller's own). The run happens in
                <root>/<program stem>-<nnn>/, the next free number; an earlier run's directory is never reused or removed.
--std           the edition, passed to the compiler as `--std`. Required: no edition is assumed.
--exe / --tree  the compiler: its path, or the checkout whose last successful build
                released it (the configuration Debug unless named; toolchain.py compiler). Exactly one is required; a compiler that does not
                exist is refused, never replaced by another.
--with          a file the program needs (a library text it copies, a data file it reads): copied in beside the
                program by its own name, or, written `<place>=<file>`, at `<place>`, a relative path under the run
                directory (`LIB-19/TXT-20=E:/x/TXT-20.cpy` for `COPY TXT-20 OF LIB-19`, §1985:XII.2.3 SR1).
                A place that is absolute or climbs out with `..` is refused, and so are two inputs at one
                place.
--stdin         the file the program reads as its standard input (a test's declared `stdin`, DESIGN-conformance-suite.md section 3.1);
                without it the standard input is closed (end of file at the first read).
--expect        compare the program's standard output with this file by the suite runner's own rule
                (conformance-suite/harness/run.py `normalize`: CR LF is LF, each line's trailing spaces and the trailing
                newlines dropped): `EXPECT: MATCH`, or `EXPECT: DIFFERS` and the differing lines with exit 1.
--compile-only  compile without `--run` (a refusal probe): the diagnostics are the result.
--source-format the reference format, passed to the compiler as `--source-format`. Without it, a conformance case's own
                header line (`*> source-format: free`, DESIGN-conformance-suite.md section 3.1) decides, as the suite
                runner's does; a program with no such line takes the compiler's default.
--timeout       seconds before the whole process tree (compiler and program) is killed (exit 124). It is killed too, with
                exit 125, when it holds more memory than the suite runner allows a test (run.py MEMORY_LIMIT).
A conformance case (a program whose header states its `source-format`) is compiled as the suite runner compiles it: each
placeholder of a name only the implementor gives (conformance-suite/harness/implementor_names.py) is replaced by the name the
Wise Owl adapter supplies, `source-format: default` passes no format option, and the default locales it asks for (`default-locales`)
are those of the run. A file given by --with is copied as it is.
The run's environment is this process's with the suite's Wise Owl adapter's `environment` over it
(conformance-suite/adapters/wiseowl.json: the USER and SYSTEM locales pinned, the message-control directory the run
directory), so a MATCH here is what the suite runner would compare.

Exit status: 2 for a refused argument (nothing is run); 124 on the timeout; 1 when --expect differs; else the
compiler's (or, with --run, the program's) own status, so a MATCH of a program that ends with a non-zero status keeps
that status: read the EXPECT line. It prints the run directory, the command, the exit status, standard output and
standard error, and keeps stdout.txt and stderr.txt in the run directory.

⛔ WHY. A probe must run where no earlier run left a file (a file the program wrote
last time changes what its OPEN or READ does now), so every agent that probed wrote its own reset, and they converged on
`rd=$R/$id; rm -rf "$rd"; mkdir -p "$rd"`: a recursive delete of a path built from variables, which is the filesystem
root when a variable is empty, and which the harness raised to the owner as a warning each time. A new numbered
directory per run needs no reset, so nothing here deletes anything. The compiler writes its outputs (`.dll`, `.g.cs`,
the runtime config) and the program its data files beside the source, so a run inside a git tree leaves them there
(untracked files under conformance-suite/cases): the root is refused inside one.

Its cases: scripts/selftests/orchestrator/run_probe/ (`PYTHONPATH=scripts python <case file>`).
"""
from __future__ import annotations

import argparse
import difflib
import os
import pathlib
import re
import shutil
import subprocess
import sys
import time

REPO = pathlib.Path(__file__).resolve().parents[2]
SUITE = REPO / "conformance-suite"
sys.path.insert(0, str(REPO / "scripts"))  # host_os, process_job, standard_streams
sys.path.insert(0, str(SUITE / "harness"))  # the suite runner's adapter reader and its output rule
import config as suite_config  # noqa: E402
import implementor_names  # noqa: E402  (the placeholders a portable case writes)
import process_memory  # noqa: E402  (what a process and its children hold)
import run as suite_run  # noqa: E402
import toolchain  # noqa: E402  (where a build releases the compiler)
from host_os import open_shared_log  # noqa: E402  (the one opener of a log this tool shares with the tree it runs)
from process_job import ProcessJob  # noqa: E402  (the one way to hold, and kill, a whole process tree)
from standard_streams import ensure_utf8  # noqa: E402

#: The suite's Wise Owl adapter: its `environment` (the USER and SYSTEM locales pinned, the message-control directory in
#: the work directory) is every probe's too, so a program prints here what it prints under the suite runner.
ADAPTER = SUITE / "adapters" / "wiseowl.json"

EXIT_REFUSED = 2
EXIT_DIFFERS = 1
EXIT_TIMEOUT = 124
EXIT_MEMORY = 125
MEMORY_LIMIT = suite_run.MEMORY_LIMIT


def git_tree_of(path: pathlib.Path) -> pathlib.Path | None:
    """The git working tree `path` lies in (the nearest of it and its ancestors holding a `.git` directory or, for a
    linked worktree or a submodule, a `.git` file), or None."""
    for p in (path, *path.parents):
        if (p / ".git").exists():
            return p
    return None


def fresh_directory(root: pathlib.Path, stem: str) -> pathlib.Path:
    """A NEW directory `<root>/<stem>-<nnn>`, the lowest free number: `mkdir` without `exist_ok` claims it, so two
    runs (two agents, one root) never share one and none is ever reused."""
    root.mkdir(parents=True, exist_ok=True)
    n = 1
    while True:
        run = root / f"{stem}-{n:03d}"
        try:
            run.mkdir()
            return run
        except FileExistsError:
            n += 1


def suite_adapter() -> suite_config.Adapter:
    """The suite's Wise Owl adapter. One that does not load stops the run (SystemExit naming its problems): a probe never
    runs under a guessed environment or name."""
    adapter, problems = suite_config.load_adapter(ADAPTER)
    if adapter is None:
        raise SystemExit(f"run_probe: the suite adapter {ADAPTER} does not load: " + "; ".join(problems))
    return adapter


def suite_environment(run: pathlib.Path, program: pathlib.Path) -> dict[str, str]:
    """This process's environment with the suite adapter's `environment` over it, `{work}` being the run directory, and the default
    locales the header of `program` asks for."""
    adapter = suite_adapter()
    asked = HEADER_LOCALES.search("\n".join(header_of(program)))
    return {**os.environ, **{k: suite_run.fill(v, {"work": str(run)}) for k, v in adapter.environment.items()},
            **(adapter.locale_environment({"user": asked["user"], "system": asked["system"]}) if asked else {})}


def header_of(program: pathlib.Path) -> list[str]:
    """The first 40 lines of a program, where a conformance case has its header."""
    with open(program, encoding="utf-8", errors="replace") as f:
        return [line for _, line in zip(range(40), f)]


def parse(argv: list[str]) -> tuple[argparse.Namespace, list[str]]:
    """The arguments, and the compiler arguments after a `--`."""
    extra: list[str] = []
    if "--" in argv:
        cut = argv.index("--")
        argv, extra = argv[:cut], argv[cut + 1:]
    ap = argparse.ArgumentParser(prog="run_probe.py", description=__doc__.split("\n\n")[0])
    ap.add_argument("program")
    ap.add_argument("--root", required=True)
    ap.add_argument("--std", required=True)
    which = ap.add_mutually_exclusive_group(required=True)
    which.add_argument("--exe")
    which.add_argument("--tree")
    ap.add_argument("--configuration", default="Debug")
    ap.add_argument("--with", dest="beside", action="append", default=[])
    ap.add_argument("--stdin")
    ap.add_argument("--expect")
    ap.add_argument("--compile-only", action="store_true")
    ap.add_argument("--timeout", type=int, default=120)
    ap.add_argument("--source-format", choices=SOURCE_FORMATS)
    return ap.parse_args(argv), extra


#: The reference formats a case header declares and the compiler takes as `--source-format`.
SOURCE_FORMATS = ("fixed", "free")
#: A conformance case's header line declaring its reference format (generate.py reads the same field).
HEADER_FORMAT = re.compile(r"\*>\s*source-format:\s*(\S+)")
#: Its header line asking for the two default locales of its run.
HEADER_LOCALES = re.compile(r"\*>\s*default-locales:\s*\{user: (?P<user>[A-Z0-9-]+), system: (?P<system>[A-Z0-9-]+)\}")
#: The value of that field for a text in fixed form that is compiled with no format option (design section 3.1).
UNSTATED = suite_config.DEFAULT_FORMAT


def declared_format(program: pathlib.Path) -> str | None:
    """The reference format the program's conformance-case header declares (its first 40 lines), or None."""
    for line in header_of(program):
        if m := HEADER_FORMAT.search(line):
            return m.group(1) if m.group(1) in (*SOURCE_FORMATS, UNSTATED) else None
    return None


def refusals(a: argparse.Namespace) -> tuple[list[str], dict]:
    """Every reason the run is refused (nothing runs when there is one), and the resolved inputs."""
    problems: list[str] = []
    root = pathlib.Path(a.root)
    if not root.is_absolute():
        problems.append(f"--root must be an absolute path, not {a.root!r}")
    elif (tree := git_tree_of(root.resolve())) is not None:
        problems.append(f"--root {root} is inside the git working tree {tree}: the compiler and the program write beside "
                        "the source, so --root must be a directory outside every git working tree")
    if a.configuration != "Debug" and a.tree is None:
        problems.append("--configuration names a checkout's build, so it needs --tree")
    exe = pathlib.Path(a.exe or "")
    if a.exe is None:
        try:
            exe = toolchain.compiler(pathlib.Path(a.tree), a.configuration)
        except FileNotFoundError as e:
            problems.append(str(e))
    elif not exe.is_file():
        problems.append(f"no compiler at {exe}")
    elif problem := toolchain.build_output_problem(a.exe):
        problems.append(problem)
    if a.timeout <= 0:
        problems.append(f"--timeout must be a positive number of seconds, not {a.timeout}")
    program = pathlib.Path(a.program).resolve()
    if not program.is_file():
        problems.append(f"no such program: {program}")
    beside: list[tuple[pathlib.PurePosixPath, pathlib.Path]] = []
    for b in a.beside:
        place, sep, source = b.partition("=") if "=" in b else ("", "", b)
        f = pathlib.Path(source).resolve()
        if not f.is_file():
            problems.append(f"no such file for --with: {f}")
        at = pathlib.PurePosixPath(place.replace("\\", "/")) if sep else pathlib.PurePosixPath(f.name)
        if sep and (not place.strip() or at.is_absolute() or pathlib.PureWindowsPath(place).drive
                    or ".." in at.parts):
            problems.append(f"the --with place {place!r} is not a relative path under the run directory")
            continue
        beside.append((at, f))
    names = [program.name] + [str(at) for at, _ in beside]
    problems += [f"two inputs share the name {n!r}: one would overwrite the other in the run directory"
                 for n in sorted({n for n in names if names.count(n) > 1})]
    stdin = pathlib.Path(a.stdin).resolve() if a.stdin else None
    if stdin is not None and not stdin.is_file():
        problems.append(f"no such file for --stdin: {stdin}")
    expect = pathlib.Path(a.expect).resolve() if a.expect else None
    if expect is not None and not expect.is_file():
        problems.append(f"no such file for --expect: {expect}")
    return problems, {"root": root, "exe": exe.resolve(), "program": program, "beside": beside, "stdin": stdin, "expect": expect}


def bounded(job: ProcessJob, seconds: float) -> int:
    """The exit status of the tree, which is killed when it runs past `seconds` (EXIT_TIMEOUT) or holds more than
    MEMORY_LIMIT bytes (EXIT_MEMORY): a program that takes all of a shared host's memory stops every other process on it."""
    memory, end = process_memory.Gauge(job.popen), time.monotonic() + seconds
    try:
        while True:
            try:
                return job.wait(min(0.2, max(0.0, end - time.monotonic())))
            except subprocess.TimeoutExpired:
                stop = EXIT_MEMORY if memory.used() > MEMORY_LIMIT else EXIT_TIMEOUT if time.monotonic() >= end else None
            if stop is not None:
                job.kill()
                return stop
    finally:
        memory.close()


def main(argv: list[str]) -> int:
    a, extra = parse(argv)
    problems, got = refusals(a)
    if problems:
        print("run_probe: REFUSED: " + "; ".join(problems), file=sys.stderr)
        return EXIT_REFUSED
    program: pathlib.Path = got["program"]
    run = fresh_directory(got["root"].resolve(), program.stem)
    if (stated := declared_format(program)) is None:
        shutil.copy2(program, run / program.name)
    else:
        (run / program.name).write_bytes(
            implementor_names.staged(program.read_bytes(), "fixed" if stated == UNSTATED else stated, suite_adapter().implementor_names))
    for at, f in got["beside"]:
        (run / at).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(f, run / at)
    fmt = a.source_format or stated
    cmd = [str(got["exe"]), program.name, "--std", a.std, *(["--source-format", fmt] if fmt not in (None, UNSTATED) else []),
           *([] if a.compile_only else ["--run"]), *extra]
    out_file, err_file = run / "stdout.txt", run / "stderr.txt"
    # files, never pipes, for the tree's output: a pipe an orphaned grandchild still holds blocks its reader (process_job);
    # stderr.txt also takes this tool's own timeout line after the tree's, so each of its opens is `open_shared_log`
    fed = open(got["stdin"], "rb") if got["stdin"] is not None else None
    with open(out_file, "wb") as out, open_shared_log(err_file) as err, \
            ProcessJob.start(cmd, cwd=run, env=suite_environment(run, program), stdin=fed or subprocess.DEVNULL, stdout=out,
                             stderr=err) as job:
        status = bounded(job, a.timeout)
    if fed is not None:
        fed.close()
    if status == EXIT_TIMEOUT:
        with open_shared_log(err_file) as err:
            err.write(f"\nrun_probe: timed out after {a.timeout} s; the process tree was killed\n".encode())
    if status == EXIT_MEMORY:
        with open_shared_log(err_file) as err:
            err.write(f"\nrun_probe: held more than {MEMORY_LIMIT} bytes of memory; the process tree was killed\n".encode())
    text_out = out_file.read_bytes().decode("utf-8", errors="replace")
    text_err = err_file.read_bytes().decode("utf-8", errors="replace")
    print(f"RUN DIRECTORY: {run}")
    print(f"COMMAND: {subprocess.list2cmdline(cmd)}")
    print(f"EXIT: {status}")
    print("--- stdout ---")
    print(text_out, end="" if text_out.endswith("\n") or not text_out else "\n")
    if text_err.strip():
        print("--- stderr ---")
        print(text_err.rstrip())
    expect: pathlib.Path | None = got["expect"]
    if expect is None:
        return status
    want = suite_run.normalize(expect.read_bytes().decode("utf-8", errors="replace"))
    printed = suite_run.normalize(text_out)
    if printed == want:
        print(f"EXPECT: MATCH ({expect.name})")
        return status
    print(f"EXPECT: DIFFERS from {expect}")
    for line in difflib.unified_diff(want.splitlines(), printed.splitlines(), "expected", "printed", lineterm=""):
        print(line)
    return EXIT_DIFFERS


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
