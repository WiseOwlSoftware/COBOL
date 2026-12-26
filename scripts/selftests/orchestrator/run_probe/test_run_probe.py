#!/usr/bin/env python3
"""Cases of run_probe.py: every refusal runs nothing, each run is a NEW
directory that keeps what the earlier run wrote, and MATCH, DIFFERS and the timeout read as the docstring says.

The compiler is this Python interpreter (`--exe sys.executable`) and each "program" is a Python script with a `.cob`
name, so the tool's command `<exe> <program> --std <std> [--run] [args]` runs the script with those arguments: the
tool is exercised end to end, through a real process tree, with no build.
Run: PYTHONPATH=scripts python scripts/selftests/orchestrator/run_probe/test_run_probe.py"""
from __future__ import annotations

import contextlib
import io
import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

rp = selftest_cases.subject(__file__)   # scripts/orchestrator/run_probe.py
EXE = sys.executable

# A program that appends one line to a data file in its directory and prints how many lines it holds: 1 in a fresh
# directory, 2 in a reused one. It also prints the arguments it was given and the files beside it.
COUNTER = (
    "import os, sys\n"
    "with open('data.txt', 'a', newline='\\n') as f:\n"
    "    f.write('x\\n')\n"
    "print('lines', sum(1 for _ in open('data.txt')))\n"
    "print('args', ' '.join(sys.argv[1:]))\n"
    "print('files', ' '.join(sorted(n for n in os.listdir('.') if not n.endswith('.txt'))))\n")
HELLO = "print('HELLO')\nprint('WORLD')\n"
SLEEPER = "import time\ntime.sleep(60)\nprint('never')\n"


def _plant(d: Path, name: str, text: str) -> Path:
    path = d / name
    path.write_bytes(text.encode("utf-8"))
    return path


def _run(*argv: str) -> tuple[int, str, str]:
    """run_probe.main in this process: (exit status, standard output, standard error); an argparse refusal is its
    SystemExit status."""
    out, err = io.StringIO(), io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        try:
            status = rp.main(list(argv))
        except SystemExit as e:
            status = e.code
    return status, out.getvalue(), err.getvalue()


def _run_directory(printed: str) -> Path:
    return Path(next(l for l in printed.splitlines() if l.startswith("RUN DIRECTORY: ")).split(": ", 1)[1])


def case_010_every_refusal_exits_2_and_runs_nothing(expect):
    d = scratch_dir("run-probe-refuse-")
    prog = _plant(d, "prog.cob", COUNTER)
    root = d / "runs"
    gitted = d / "tree"
    (gitted / ".git").mkdir(parents=True)     # a working tree's marker: the root below it is inside a git tree
    (d / "other").mkdir()
    twin = _plant(d / "other", "prog.cob", "")
    cases = {
        "a relative root": (["--root", "runs", "--std", "85", "--exe", EXE, str(prog)], "must be an absolute path"),
        "a root inside a git tree": (["--root", str(gitted / "runs"), "--std", "85", "--exe", EXE, str(prog)],
                                     "inside the git working tree"),
        "a compiler that does not exist": (["--root", str(root), "--std", "85", "--exe", str(d / "no.exe"), str(prog)],
                                           "no compiler at"),
        "a checkout with no build": (["--root", str(root), "--std", "85", "--tree", str(d), str(prog)],
                                     "no compiler released in"),
        "a configuration without --tree": (["--root", str(root), "--std", "85", "--exe", EXE, "--configuration",
                                            "Release", str(prog)], "needs --tree"),
        "a program that does not exist": (["--root", str(root), "--std", "85", "--exe", EXE, str(d / "none.cob")],
                                          "no such program"),
        "a --with file that does not exist": (["--root", str(root), "--std", "85", "--exe", EXE, "--with",
                                               str(d / "lib.cpy"), str(prog)], "no such file for --with"),
        "an --expect file that does not exist": (["--root", str(root), "--std", "85", "--exe", EXE, "--expect",
                                                  str(d / "prog.out"), str(prog)], "no such file for --expect"),
        "a --with file named like the program": (["--root", str(root), "--std", "85", "--exe", EXE, "--with",
                                                  str(twin), str(prog)], "share the name 'prog.cob'"),
        "a timeout that is not positive": (["--root", str(root), "--std", "85", "--exe", EXE, "--timeout", "0",
                                            str(prog)], "--timeout must be a positive"),
    }
    for label, (argv, says) in cases.items():
        status, printed, said = _run(*argv)
        expect(f"{label}: exit 2, the reason named, nothing printed as a run",
               status == 2 and says in said and printed == "", f"got {(status, said.strip()[:160], printed[:80])}")
        expect.equal(f"{label}: ... and nothing ran", status == 2 and not root.exists(), True)
    for label, argv in {"no --std": ["--root", str(root), "--exe", EXE, str(prog)],
                        "neither --exe nor --tree": ["--root", str(root), "--std", "85", str(prog)],
                        "both --exe and --tree": ["--root", str(root), "--std", "85", "--exe", EXE, "--tree", str(d),
                                                  str(prog)]}.items():
        expect.equal(f"{label}: refused by the argument parser (exit 2), nothing ran",
                     (_run(*argv)[0], root.exists()), (2, False))


def case_020_each_run_is_a_new_directory_and_none_is_removed(expect):
    d = scratch_dir("run-probe-fresh-")
    prog = _plant(d, "prog.cob", COUNTER)
    root = d / "runs"
    first = _run("--root", str(root), "--std", "85", "--exe", EXE, str(prog))
    second = _run("--root", str(root), "--std", "85", "--exe", EXE, str(prog))
    expect.equal("both runs exit 0", (first[0], second[0]), (0, 0))
    one, two = _run_directory(first[1]), _run_directory(second[1])
    expect.equal("the runs are prog-001 and prog-002 under the root (as the tool resolves it)", (one, two),
                 (root.resolve() / "prog-001", root.resolve() / "prog-002"))
    expect.equal("the second run did not see the first one's data file: each printed one line",
                 ("lines 1" in first[1], "lines 1" in second[1]), (True, True))
    expect.equal("the first run's directory is kept whole: its program, its data file, its captured streams",
                 sorted(p.name for p in one.iterdir()), ["data.txt", "prog.cob", "stderr.txt", "stdout.txt"])
    expect.equal("stdout.txt holds what the run printed", (one / "stdout.txt").read_bytes().decode().splitlines()[0],
                 "lines 1")
    expect("the report names the command and the exit status",
           "COMMAND: " in first[1] and "--std 85 --run" in first[1] and "EXIT: 0" in first[1], first[1])


def case_030_with_files_compile_only_and_extra_arguments(expect):
    d = scratch_dir("run-probe-args-")
    prog = _plant(d, "prog.cob", COUNTER)
    lib = _plant(d, "lib.cpy", "copied\n")
    status, printed, _ = _run("--root", str(d / "runs"), "--std", "2002", "--exe", EXE, "--with", str(lib),
                              "--compile-only", str(prog), "--", "-x", "y")
    expect.equal("exit 0", status, 0)
    expect.equal("--compile-only drops --run; the words after `--` reach the compiler; --std is passed as given",
                 next(l for l in printed.splitlines() if l.startswith("args ")), "args --std 2002 -x y")
    expect.equal("a --with file is copied in beside the program",
                 next(l for l in printed.splitlines() if l.startswith("files ")), "files lib.cpy prog.cob")


def case_031_the_source_format_is_the_case_header_s_unless_named(expect):
    d = scratch_dir("run-probe-format-")
    free = _plant(d, "free.cob", "# *> source-format: free\n" + COUNTER)
    plain = _plant(d, "plain.cob", COUNTER)
    args = lambda printed: next(l for l in printed.splitlines() if l.startswith("args "))  # noqa: E731
    _, printed, _ = _run("--root", str(d / "runs"), "--std", "2002", "--exe", EXE, "--compile-only", str(free))
    expect.equal("a case header's `source-format: free` reaches the compiler", args(printed),
                 "args --std 2002 --source-format free")
    _, printed, _ = _run("--root", str(d / "runs"), "--std", "2002", "--exe", EXE, "--compile-only", str(plain))
    expect.equal("a program with no header line takes the compiler's default", args(printed), "args --std 2002")
    _, printed, _ = _run("--root", str(d / "runs"), "--std", "2002", "--exe", EXE, "--compile-only",
                         "--source-format", "fixed", str(free))
    expect.equal("--source-format overrides the header", args(printed), "args --std 2002 --source-format fixed")
    unstated = _plant(d, "unstated.cob", "# *> source-format: default\n" + COUNTER)
    _, printed, _ = _run("--root", str(d / "runs"), "--std", "2002", "--exe", EXE, "--compile-only", str(unstated))
    expect.equal("a case header's `source-format: default` passes no option", args(printed), "args --std 2002")
    status, _, _ = _run("--root", str(d / "runs"), "--std", "2002", "--exe", EXE, "--source-format", "loose", str(plain))
    expect.equal("a format the compiler does not take is refused", status, 2)


def case_032_stdin_feeds_the_program_a_declared_file_and_is_closed_otherwise(expect):
    """A test's declared standard input (DESIGN-conformance-suite.md section 3.1) reaches the program with `--stdin`; without it the
    program reads end of file at once."""
    d = scratch_dir("run-probe-stdin-")
    prog = _plant(d, "prog.cob", "import sys\nprint('read', repr(sys.stdin.read()))\n")
    given = _plant(d, "in.txt", "ABC\n")
    _, fed, _ = _run("--root", str(d / "runs"), "--std", "85", "--exe", EXE, "--stdin", str(given), str(prog))
    expect.equal("the declared file is the program's standard input", "read 'ABC\\n'" in fed, True)
    _, closed, _ = _run("--root", str(d / "runs"), "--std", "85", "--exe", EXE, str(prog))
    expect.equal("with no --stdin the standard input is at end of file", "read ''" in closed, True)
    status, _, said = _run("--root", str(d / "runs"), "--std", "85", "--exe", EXE, "--stdin", str(d / "none.txt"), str(prog))
    expect.equal("a --stdin file that does not exist is refused", (status, "no such file for --stdin" in said), (2, True))


def case_035_a_with_place_stages_a_library_directory(expect):
    """`--with <place>=<file>` puts the file at that relative place under the run directory, so a probe
    of `COPY text-name OF library-name` can supply its library; a place outside the run directory is refused."""
    d = scratch_dir("run-probe-place-")
    prog = _plant(d, "prog.cob", COUNTER)
    lib = _plant(d, "TXT-20.cpy", "copied\n")
    data = _plant(d, "rec.dat", "data\n")
    status, printed, _ = _run("--root", str(d / "runs"), "--std", "85", "--exe", EXE, "--with", f"LIB-19/TXT-20={lib}",
                              "--with", str(data), str(prog))
    run = _run_directory(printed)
    expect.equal("exit 0", status, 0)
    expect.equal("the library text is at its place, its file name the place's, the plain --with file beside the program",
                 ((run / "LIB-19" / "TXT-20").read_text(), (run / "rec.dat").is_file(),
                  (run / "TXT-20.cpy").exists()), ("copied\n", True, False))
    root = d / "refused"
    for label, place in {"a place that climbs out": "../TXT-20", "an absolute place": "/x/TXT-20",
                         "a place with a drive": "C:/x/TXT-20", "an empty place": ""}.items():
        status, printed, said = _run("--root", str(root), "--std", "85", "--exe", EXE, "--with", f"{place}={lib}",
                                     str(prog))
        expect(f"{label} is refused (exit 2), nothing ran",
               status == 2 and "not a relative path under the run directory" in said and not root.exists(),
               f"got {(status, said.strip()[:160])}")
    status, _, said = _run("--root", str(root), "--std", "85", "--exe", EXE, "--with", f"L/T={lib}", "--with",
                           f"L/T={data}", str(prog))
    expect("two inputs at one place are refused (exit 2)", status == 2 and "share the name 'L/T'" in said, said)


def case_040_expect_match_and_differs(expect):
    d = scratch_dir("run-probe-expect-")
    prog = _plant(d, "hello.cob", HELLO)
    same = _plant(d, "same.out", "HELLO  \r\nWORLD\r\n\r\n")    # the suite's rule: CR LF, trailing spaces and newlines aside
    other = _plant(d, "other.out", "HELLO\nEARTH\n")
    status, printed, _ = _run("--root", str(d / "runs"), "--std", "85", "--exe", EXE, "--expect", str(same), str(prog))
    expect.equal("MATCH: the program's own status, and `EXPECT: MATCH`", (status, "EXPECT: MATCH (same.out)" in printed),
                 (0, True))
    status, printed, _ = _run("--root", str(d / "runs"), "--std", "85", "--exe", EXE, "--expect", str(other), str(prog))
    expect.equal("DIFFERS: exit 1, `EXPECT: DIFFERS`, and the differing lines",
                 (status, "EXPECT: DIFFERS" in printed, "-EARTH" in printed.splitlines(), "+WORLD" in printed.splitlines()),
                 (1, True, True, True))


def case_050_a_run_past_its_timeout_is_killed_and_exits_124(expect):
    d = scratch_dir("run-probe-timeout-")
    prog = _plant(d, "slow.cob", SLEEPER)
    status, printed, _ = _run("--root", str(d / "runs"), "--std", "85", "--exe", EXE, "--timeout", "1", str(prog))
    run = _run_directory(printed)
    expect.equal("exit 124, and the timeout is written to stderr.txt and printed",
                 (status, "timed out after 1 s" in (run / "stderr.txt").read_bytes().decode(), "timed out" in printed),
                 (124, True, True))
    expect.equal("the program never reached its print", "never" in printed, False)


def case_051_a_run_past_its_memory_is_killed_and_exits_125(expect):
    d = scratch_dir("run-probe-memory-")
    prog = _plant(d, "large.cob", "import time\nheld = bytearray(400_000_000)\nheld[::4096] = b'x' * len(held[::4096])\n"
                                  "time.sleep(60)\nprint('never')\n")
    limit, rp.MEMORY_LIMIT = rp.MEMORY_LIMIT, 200_000_000
    try:
        status, printed, _ = _run("--root", str(d / "runs"), "--std", "85", "--exe", EXE, str(prog))
    finally:
        rp.MEMORY_LIMIT = limit
    expect.equal("exit 125, the reason printed, and the program ended before its print",
                 (status, "more than 200000000 bytes of memory" in printed, "never" in printed), (125, True, False))


def case_055_the_run_has_the_suite_adapter_s_environment(expect):
    d = scratch_dir("run-probe-env-")
    prog = _plant(d, "env.cob", "import os\nfor k in ('WISEOWL_COBOL_USER_LOCALE', 'WISEOWL_COBOL_SYSTEM_LOCALE', 'WISEOWL_COBOL_MCS'):\n"
                                "    print(k, os.environ.get(k))\n")
    status, printed, _ = _run("--root", str(d / "runs"), "--std", "85", "--exe", EXE, str(prog))
    run = _run_directory(printed)
    adapter, _ = rp.suite_config.load_adapter(rp.ADAPTER)
    want = {k: v.replace("{work}", str(run)) for k, v in adapter.environment.items()}
    expect.equal("every variable of the adapter's environment reaches the program, {work} being the run directory",
                 (status, {k: v for k, v in (l.split(" ", 1) for l in printed.splitlines() if l.startswith(tuple(want)))}),
                 (0, want))


def case_060_a_tree_resolves_its_built_compiler(expect):
    d = scratch_dir("run-probe-tree-")
    status, _, said = _run("--root", str(d / "runs"), "--std", "85", "--tree", str(d), "--configuration", "Release",
                           str(_plant(d, "p.cob", HELLO)))
    expect("an unbuilt configuration is refused, naming the file it looked for",
           status == 2 and str(d / "release" / "Release" / "latest") in said, said)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
