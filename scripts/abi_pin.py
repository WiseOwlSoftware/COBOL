#!/usr/bin/env python3
"""abi_pin.py — THE RUNTIME ABI PIN, a file nobody edits by hand (docs/rearchitecture/DESIGN-external-repository.md
section 15.4; tests/WiseOwl.Cobol.Tests.Unit/RuntimeAbiPinDriftTests.cs).

    python scripts/abi_pin.py bump --runtime-major     # an incompatible change to PublicAPI.Shipped.txt or a codec's image
    python scripts/abi_pin.py bump --runtime-minor     # an added public member (PublicAPI.Unshipped.txt)
    python scripts/abi_pin.py bump --call-abi          # a compiler-side change to what crosses a CALL (RuntimeAbi.CallAbi)
    python scripts/abi_pin.py repin                    # no bump: the hashes moved and nothing incompatible did (a rename)
    python scripts/abi_pin.py settle [--stage]         # after resolving a conflict in the pin: agree the tree with its counters
    python scripts/abi_pin.py --self-test

THE PIN (`src/WiseOwl.Cobol.Runtime/RuntimeAbi.pin`): the runtime major and the hash of what it guards (the shipped public
surface and the codecs' images), the runtime minor and the hash of what it guards (the members added since), the call ABI and the
hash of the boundary-layout fixture's compiler-side decisions. `RuntimeAbiPinDriftTests` re-measures all six and is red when the
tree's measurement is not the pin. A raised major starts the minor at 0 again.

⛔ WHY A FILE, AND WHY A TOOL. The pins are not constants in that test, and the numbers are not hand-edited in
`WiseOwl.Cobol.Runtime.csproj` and `RuntimeAbi.CallAbi`: a branch that touches the runtime's surface re-derives the hashes
by hand and bumps the major, so two such branches always conflict, and the resolution is never a line edit: the merged tree
has its OWN hash, which no branch measured, and its own major (main at major 17 plus a branch that adds an overload to
AnnuityDec(CobolRounding, CobolDec, long) merge to an incompatible change against 17: major 18).
So an author runs `bump` or `repin`, which edits the three places a number lives and has the test WRITE the measurement
(`WISEOWL_COBOL_WRITE_ABI_PIN=1`, as `WISEOWL_COBOL_WRITE_DIAGNOSTICS_DOC` has its test write the diagnostics render).

⛔ NO MERGE DRIVER (owner, kb/Work PB5110: "No custom merge drivers are required"). Two branches that both changed the pin
conflict in plain git, here and in the merge queue alike, and the finisher regenerates: take main's pin, re-apply this branch's
own bump (`bump`, or `repin`), and the measuring test writes the hashes of the merged tree. A wrong resolution is red at
`RuntimeAbiPinDriftTests` and at the public-API analyzers (RS0016, RS0017). `settle --stage` is the same step for a merge in
progress: it writes the pin's counters into `WiseOwl.Cobol.Runtime.csproj` and `RuntimeAbi.cs`, measures the tree and stages the three.

⛔ A SETTLE THAT FAILS SAYS WHOSE FAILURE IT IS. `settle` returns a `Failure(cause, why)`, the cause one of
two classes, by who can fix it: MERGE_BLOCKED
(the host's: a build output another process holds, a full disk, a command that cannot start, a git write refused; no finisher
can fix it and a retry may clear it) or MERGE_FAILED (the tree's own: a malformed pin or owned file, a build or the
measuring test that is red, a measurement that wrote no pin).
"""
from __future__ import annotations

import argparse
import pathlib
import re
import subprocess
import sys
from typing import Callable, NamedTuple

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from test_population import scrubbed_env  # noqa: E402  (scripts/: the gate-environment scrub)
from standard_streams import ensure_utf8  # noqa: E402

PIN_PATH = "src/WiseOwl.Cobol.Runtime/RuntimeAbi.pin"
RUNTIME_PROJECT_PATH = "src/WiseOwl.Cobol.Runtime/WiseOwl.Cobol.Runtime.csproj"
CALL_ABI_PATH = "src/WiseOwl.Cobol.Runtime/Control/RuntimeAbi.cs"
#: The files `settle` writes and stages.
OWNED = (PIN_PATH, RUNTIME_PROJECT_PATH, CALL_ABI_PATH)
UNMEASURED = "UNMEASURED"
COUNTERS = ("runtime-major", "runtime-minor", "call-abi")
HASHES = ("runtime-hash", "added-hash", "boundary-hash")
KEYS = ("runtime-major", "runtime-hash", "runtime-minor", "added-hash", "call-abi", "boundary-hash")
WRITE_VARIABLE = "WISEOWL_COBOL_WRITE_ABI_PIN"
TEST_PROJECT = "tests/WiseOwl.Cobol.Tests.Unit/WiseOwl.Cobol.Tests.Unit.csproj"
TEST_FILTER = "FullyQualifiedName~RuntimeAbiPinDriftTests"
NL = chr(10)
_VERSION = re.compile(r"(<AssemblyVersion>)(\d+\.\d+)(\.0\.0</AssemblyVersion>)")
_CALL_ABI = re.compile(r"(public static int CallAbi \{ get; \} = )(\d+)(;)")
#: THE TWO CLASSES OF A SETTLE THAT COULD NOT BE COMPLETED, by who can fix it. BLOCKED is a cause outside the tree, which no
#: finisher fixes and a retry may clear; FAILED is the merged tree's own. The settle's Failure carries them.
MERGE_BLOCKED, MERGE_FAILED = "merge-blocked", "merge-failed"
#: What a failed build or test run says when the cause is the host's, not the tree's, ON A LINE THAT REPORTS THE FAILURE
#:: MSBuild's copy of an output over a file another process holds, once its retries are spent (`error
#: MSB3027`, or `error MSB3021`: the language server of a session holds an analyzer DLL, an antivirus scan holds a new
#: one), a full disk, and a command that cannot start (an OSError from the spawn itself,
#: when there is no `dotnet` on the PATH).
_HOST_ERROR = re.compile(r"\berror\s+MSB3027\b|\berror\s+MSB3021\b", re.IGNORECASE)
_HOST_PHRASE = re.compile(r"being used by another process|is locked by|not enough space on the disk"
                          r"|No space left on device|FileNotFoundError", re.IGNORECASE)
#: MSBuild's transient notice, which the `Build FAILED` summary repeats: `warning MSB3026: Could not copy ... Beginning
#: retry 1 in 1000ms ... The file is locked by: ...` says a copy is being retried, not that anything failed. It carries
#: the held-file phrases, so reading it as a cause called every build that retried once and then failed to compile the
#: host's, and the landing stopped for the operator instead of going to a finisher.
_RETRY_NOTICE = re.compile(r"\bwarning\s+[A-Za-z]+\d+\s*:", re.IGNORECASE)


def host_caused(output: str) -> bool:
    """True when `output` reports a failure whose cause is the host's (_HOST_ERROR, _HOST_PHRASE), read line by line: a
    warning line (_RETRY_NOTICE) reports no failure, so the phrases it carries count for nothing."""
    return any(_HOST_ERROR.search(ln) or (_HOST_PHRASE.search(ln) and not _RETRY_NOTICE.search(ln))
               for ln in output.splitlines())


class Failure(NamedTuple):
    """Why a settle did not settle: `cause`, the tag of the NOT_RUN_CAUSES row (MERGE_BLOCKED or MERGE_FAILED) that
    classifies it, and `why`, what to tell a person."""
    cause: str
    why: str


Runner = Callable[[pathlib.Path], "Failure | None"]


def failure(why: str, output: str = "") -> Failure:
    """The Failure of a command that exited non-zero: MERGE_BLOCKED when its FULL `output` names a cause of the host's
    (host_caused), else MERGE_FAILED. The caller keeps only the tail of the output in `why`, and the error that decides
    the class can be above that tail, so the class is read from the whole output."""
    return Failure(MERGE_BLOCKED if host_caused(output) else MERGE_FAILED, why)


def parse(text: str) -> dict[str, str] | None:
    """{key: value} of the pin's six lines (comment and blank lines aside), or None when it does not hold exactly them."""
    out: dict[str, str] = {}
    for ln in text.split(NL):
        if not ln.strip() or ln.lstrip().startswith("#"):
            continue
        parts = ln.split()
        if len(parts) != 2 or parts[0] not in KEYS or parts[0] in out:
            return None
        out[parts[0]] = parts[1]
    return out if set(out) == set(KEYS) else None


def with_values(text: str, values: dict[str, str]) -> str:
    """`text` with each key's value line replaced: the header and the order are the file's own."""
    return NL.join(f"{ln.split()[0]} {values[ln.split()[0]]}" if ln.split()[:1] and ln.split()[0] in values
                   and not ln.lstrip().startswith("#") else ln for ln in text.split(NL))


def _sub(path: pathlib.Path, pattern: re.Pattern, number: str) -> None:
    text = path.read_text(encoding="utf-8")
    new, n = pattern.subn(lambda m: m.group(1) + number + m.group(3), text, count=1)
    if n != 1:
        raise ValueError(f"{path.name}: the {pattern.pattern} line is not there exactly once")
    path.write_bytes(new.encode("utf-8"))


def run_measurement(repo: pathlib.Path) -> Failure | None:
    """Build the Unit tests and run RuntimeAbiPinDriftTests in WRITE mode: None, or why it failed, classified (failure: a build output another process holds is the host's, MERGE_BLOCKED, and a
    command that cannot start is too). The filter is asserted to select something first (filter_population.py: vstest
    answers an unmatched filter with a passing run of zero tests) and the run is scrubbed of the narrowing
    environment (test_population.scrubbed_env); the write switch is the one variable added."""
    spawn = {"cwd": repo, "capture_output": True, "text": True, "encoding": "utf-8", "errors": "replace"}
    try:
        guard = subprocess.run([sys.executable, str(HERE / "filter_population.py"), "--filter", TEST_FILTER, "--filtered",
                                TEST_PROJECT, "--allow-build"], env=scrubbed_env(), **spawn)
        if guard.returncode != 0:
            said = guard.stdout + guard.stderr
            return failure(f"the measuring filter's population check failed (filter_population.py rc {guard.returncode}):{NL}{said}", said)
        run = ["dotnet", "test", TEST_PROJECT, "-c", "Debug", "--filter", TEST_FILTER, "--nologo"]
        p = subprocess.run(run, env={**scrubbed_env(), WRITE_VARIABLE: "1"}, **spawn)
    except OSError as e:
        return Failure(MERGE_BLOCKED, f"a command of the measurement could not start ({e}): is the .NET SDK installed?")
    said = p.stdout + p.stderr
    return None if p.returncode == 0 else failure(f"the measuring run exited {p.returncode}:{NL}" + NL.join(said.split(NL)[-40:]), said)


def settle(repo: pathlib.Path, *, stage: bool = True, measure: Runner = run_measurement) -> Failure | None:
    """Make the tree agree with the pin's counters and measure its hashes: the counters are written into
    WiseOwl.Cobol.Runtime.csproj (the major and the minor) and RuntimeAbi.cs (the call ABI), `measure` builds the tree and has the test write
    the hashes, and the owned files are staged (`stage`, for a merge in progress). None, or the Failure: MERGE_FAILED
    for the tree's own (the pin or an owned file is malformed, the measurement wrote no pin), MERGE_BLOCKED for a
    host that refused a write (the measurement classifies its own, run_measurement)."""
    try:
        pin = parse((repo / PIN_PATH).read_text(encoding="utf-8"))
    except OSError as e:
        return Failure(MERGE_FAILED, f"{PIN_PATH} cannot be read ({e})")
    if pin is None:
        return Failure(MERGE_FAILED, f"{PIN_PATH} does not hold exactly {', '.join(KEYS)}")
    try:
        _sub(repo / RUNTIME_PROJECT_PATH, _VERSION, f"{pin['runtime-major']}.{pin['runtime-minor']}")
        _sub(repo / CALL_ABI_PATH, _CALL_ABI, pin["call-abi"])
    except ValueError as e:
        return Failure(MERGE_FAILED, str(e))
    except OSError as e:
        return Failure(MERGE_BLOCKED, f"an owned file could not be read or written ({e})")
    if why := measure(repo):
        return why
    after = parse((repo / PIN_PATH).read_text(encoding="utf-8"))
    if after is None or UNMEASURED in after.values() or any(after[k] != pin[k] for k in COUNTERS):
        return Failure(MERGE_FAILED, f"the measurement did not write {PIN_PATH} (hashes measured, counters as merged)")
    if stage:
        added = subprocess.run(["git", "add", "--", *OWNED], cwd=repo, capture_output=True, text=True)
        if added.returncode != 0:
            return Failure(MERGE_BLOCKED, f"git add of the settled files failed: {added.stderr.strip()}")
    return None


def bump(repo: pathlib.Path, *, runtime_major: bool = False, runtime_minor: bool = False, call_abi: bool = False,
         measure: Runner = run_measurement) -> Failure | None:
    """An author's bump: raise the named counters (a new major starts at minor 0), mark the hashes UNMEASURED and settle (nothing staged), so the tree's
    measurement replaces them."""
    path = repo / PIN_PATH
    text = path.read_text(encoding="utf-8")
    pin = parse(text)
    if pin is None:
        return Failure(MERGE_FAILED, f"{PIN_PATH} does not hold exactly {', '.join(KEYS)}")
    values = {**pin, **{k: UNMEASURED for k in HASHES}}
    if runtime_major:
        values["runtime-major"], values["runtime-minor"] = str(int(pin["runtime-major"]) + 1), "0"
    elif runtime_minor:
        values["runtime-minor"] = str(int(pin["runtime-minor"]) + 1)
    if call_abi:
        values["call-abi"] = str(int(pin["call-abi"]) + 1)
    path.write_bytes(with_values(text, values).encode("utf-8"))
    return settle(repo, stage=False, measure=measure)


def self_test() -> int:
    from scratch_repo import ScratchRepo, remove_tree, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    failures: list[str] = []

    def expect(label: str, ok: bool, detail: str = "") -> None:
        print(f"  {'PASS' if ok else 'FAIL'}  {label}" + (f"  ({detail})" if detail and not ok else ""))
        if not ok:
            failures.append(label)

    def pin(major: int, rh: str, abi: int, bh: str, minor: int = 4, ah: str = "CCCC") -> str:
        return (f"# header{NL}runtime-major {major}{NL}runtime-hash {rh}{NL}runtime-minor {minor}{NL}added-hash {ah}{NL}call-abi {abi}{NL}"
                f"boundary-hash {bh}{NL}")
    base = pin(17, "AAAA", 2, "BBBB")
    expect("parse: the six keys, comments aside; anything else is not a pin",
           parse(base) == {"runtime-major": "17", "runtime-hash": "AAAA", "runtime-minor": "4", "added-hash": "CCCC",
                            "call-abi": "2", "boundary-hash": "BBBB"}
           and parse("runtime-major 17") is None and parse(base + "extra 1" + NL) is None
           and parse(base + "call-abi 3" + NL) is None)
    root = scratch_dir("abi-pin-selftest-")
    try:
        repo = ScratchRepo.init(root / "repo").path
        for rel, text in ((PIN_PATH, pin(18, UNMEASURED, 3, UNMEASURED, ah=UNMEASURED)),
                          (RUNTIME_PROJECT_PATH, "<Project><AssemblyVersion>17.0.0.0</AssemblyVersion></Project>" + NL),
                          (CALL_ABI_PATH, "    public static int CallAbi { get; } = 2;" + NL)):
            (repo / rel).parent.mkdir(parents=True, exist_ok=True)
            (repo / rel).write_bytes(text.encode("utf-8"))
        s = ScratchRepo(repo)
        s.git("add", "-A")
        s.git("commit", "-q", "-m", "x")
        seen: list[str] = []

        def writes(r: pathlib.Path) -> Failure | None:     # the test's write mode: the tree's live numbers and hashes
            seen.append((r / RUNTIME_PROJECT_PATH).read_text(encoding="utf-8") + (r / CALL_ABI_PATH).read_text(encoding="utf-8"))
            (r / PIN_PATH).write_bytes(with_values((r / PIN_PATH).read_text(encoding="utf-8"),
                                                   {"runtime-hash": "1111", "added-hash": "3333", "boundary-hash": "2222"}).encode("utf-8"))
            return None
        why = settle(repo, measure=writes)
        expect("settle: the pin's counters are written into the runtime's project and RuntimeAbi.cs BEFORE the measurement, the "
               "test's hashes land in the pin, and the owned files are staged",
               why is None and "<AssemblyVersion>18.4.0.0</AssemblyVersion>" in seen[0] and "CallAbi { get; } = 3;" in seen[0]
               and parse((repo / PIN_PATH).read_text(encoding="utf-8")) == {
                   "runtime-major": "18", "runtime-hash": "1111", "runtime-minor": "4", "added-hash": "3333", "call-abi": "3",
                   "boundary-hash": "2222"}
               and UNMEASURED not in parse((repo / PIN_PATH).read_text(encoding="utf-8")).values()
               and set(s.git("diff", "--cached", "--name-only").split()) == set(OWNED),
               f"{why} {seen}")
        (repo / PIN_PATH).write_bytes(pin(18, UNMEASURED, 3, UNMEASURED).encode("utf-8"))
        exited = Failure(MERGE_FAILED, "the measuring run exited 1")
        silent = settle(repo, measure=lambda r: None)
        expect("settle: a measurement that fails, or writes nothing, is the reason, never a pass; the measurement's own "
               "class passes through, and a measurement that wrote nothing is the tree's own (MERGE_FAILED)",
               settle(repo, measure=lambda r: exited) == exited and silent is not None and "did not write" in silent.why
               and silent.cause == MERGE_FAILED)
        long_output = NL.join(["error MSB3027: Could not copy SourceGen.dll. The file is locked by: csharp-ls (62616)"]
                              + [f"line {i}" for i in range(100)])
        expect("failure: a build output another process holds (MSB3027, MSB3021), a full disk and a command that cannot "
               "start are MERGE_BLOCKED, read from the WHOLE output though the message keeps only its tail; a compile "
               "error or a red test is MERGE_FAILED (kb/Work PB3673)",
               failure("tail", long_output).cause == MERGE_BLOCKED
               and failure("x", "error MSB3021: Unable to copy file").cause == MERGE_BLOCKED
               and failure("x", "System.IO.IOException: There is not enough space on the disk.").cause == MERGE_BLOCKED
               and failure("x", "FileNotFoundError: [WinError 2] The system cannot find the file specified").cause == MERGE_BLOCKED
               and failure("x", "error CS0103: The name 'x' does not exist in the current context").cause == MERGE_FAILED
               and failure("x", "Failed RuntimeAbiPinDriftTests.RuntimeHash_IsThePin").cause == MERGE_FAILED
               and failure("x").cause == MERGE_FAILED)
        retry = ('a.csproj : warning MSB3026: Could not copy "a.dll" to "b.dll". Beginning retry 1 in 1000ms. The '
                 'process cannot access the file because it is being used by another process. The file is locked by: '
                 '"csharp-ls (62616)"')
        compiled = "error CS0103: The name 'x' does not exist in the current context" + NL + "Build FAILED."
        expect("failure: MSBuild's transient copy-retry WARNING (MSB3026, which carries the held-file phrases) is no cause: "
               "a retried copy followed by a compile error is MERGE_FAILED, a finisher's, and the same retry followed by "
               "the error MSB3027 that ends the retries stays MERGE_BLOCKED, whichever line comes first (kb/Work PB3809)",
               failure("x", retry + NL + compiled).cause == MERGE_FAILED
               and failure("x", compiled + NL + retry).cause == MERGE_FAILED
               and failure("x", retry).cause == MERGE_FAILED
               and failure("x", retry + NL + "error MSB3027: Could not copy a.dll. Exceeded retry count of 10. Failed."
                           + NL + compiled).cause == MERGE_BLOCKED
               and failure("x", "System.IO.IOException: The process cannot access the file 'a.dll' because it is being "
                           "used by another process.").cause == MERGE_BLOCKED)
        (repo / RUNTIME_PROJECT_PATH).write_bytes(b"<Project />")
        malformed = settle(repo, measure=writes)
        expect("settle: an owned file that lacks the line the settle rewrites is the tree's own (MERGE_FAILED), and "
               "the measurement never runs",
               malformed is not None and malformed.cause == MERGE_FAILED and "not there exactly once" in malformed.why
               and len(seen) == 1, f"{malformed}")
        (repo / RUNTIME_PROJECT_PATH).write_bytes(("<Project><AssemblyVersion>17.0.0.0</AssemblyVersion></Project>" + NL).encode("utf-8"))
        (repo / PIN_PATH).write_bytes(pin(18, "1111", 3, "2222").encode("utf-8"))
        fresh = bump(repo, runtime_major=True, call_abi=False, measure=writes)
        expect("bump: the named counter rises by one, the call ABI stays, a new major starts at minor 0, and the tree is measured "
               "(nothing staged by it)",
               fresh is None and parse((repo / PIN_PATH).read_text(encoding="utf-8"))["runtime-major"] == "19"
               and parse((repo / PIN_PATH).read_text(encoding="utf-8"))["call-abi"] == "3"
               and "<AssemblyVersion>19.0.0.0</AssemblyVersion>" in (repo / RUNTIME_PROJECT_PATH).read_text(encoding="utf-8"), f"{fresh}")
        added = bump(repo, runtime_minor=True, measure=writes)
        after = parse((repo / PIN_PATH).read_text(encoding="utf-8"))
        expect("bump: an added member raises the minor and leaves the major",
               added is None and (after["runtime-major"], after["runtime-minor"], after["call-abi"]) == ("19", "1", "3")
               and "<AssemblyVersion>19.1.0.0</AssemblyVersion>" in (repo / RUNTIME_PROJECT_PATH).read_text(encoding="utf-8"), f"{added} {after}")
    finally:
        remove_tree(root)
    # THE REAL TREE: the pin is a measured file nobody hand-edits; it holds exactly the six lines the measuring test
    # reads, in its order, and never UNMEASURED on a committed tree.
    real = (HERE.parent / PIN_PATH).read_text(encoding="utf-8")
    keys = [ln.split()[0] for ln in real.split(NL) if ln.strip() and not ln.lstrip().startswith("#")]
    expect("real tree: the pin holds the six measured lines in order, none of them UNMEASURED",
           keys == list(KEYS) and parse(real) is not None and UNMEASURED not in parse(real).values(), f"{keys}")
    print(f"abi_pin self-test: {'FAIL' if failures else 'PASS'}")
    return 1 if failures else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split(NL)[0])
    ap.add_argument("--self-test", action="store_true")
    sub = ap.add_subparsers(dest="cmd")
    b = sub.add_parser("bump")
    b.add_argument("--runtime-major", action="store_true")
    b.add_argument("--runtime-minor", action="store_true")
    b.add_argument("--call-abi", action="store_true")
    sub.add_parser("repin")
    st = sub.add_parser("settle")
    st.add_argument("--stage", action="store_true", help="stage the files it writes (a merge in progress)")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    repo = pathlib.Path(subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True).stdout.strip())
    if a.cmd == "bump" and (a.runtime_major or a.runtime_minor or a.call_abi):
        err = bump(repo, runtime_major=a.runtime_major, runtime_minor=a.runtime_minor, call_abi=a.call_abi)
    elif a.cmd == "repin":
        err = bump(repo)
    elif a.cmd == "settle":
        err = settle(repo, stage=a.stage)
    else:
        ap.print_help()
        return 2
    if err:
        print(f"abi_pin: [{err.cause}] {err.why}", file=sys.stderr)
        return 1
    print("abi_pin: the pin, WiseOwl.Cobol.Runtime.csproj and RuntimeAbi.cs agree and the tree is measured")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
