#!/usr/bin/env python3
"""compare_oracle.py — the behavior-neutrality comparison every restructuring wave runs (kb/Work PB2116;
docs/rearchitecture/DESIGN-architecture-review.md §4).

Compares two oracle captures CASE BY CASE, never by totals: every case whose emitted C# or diagnostic stream
differs is printed with its id (which names the program, or construct, and the edition), and so is every case one
capture has and the other lacks. Exit 0 only when the two are identical; a wave's DEVLOG entry either shows the
IDENTICAL line or explains every difference (a renamed runtime helper is the only expected class).

THE BASELINE IS THE CHANGE'S OWN BASE COMMIT, CAPTURED (kb/Work PB3107). A capture is a pure function of its commit
(DESIGN-architecture-review.md §4.1: two captures of one commit are identical), so nothing is committed: the baseline
is the capture of the commit the change departs from, by default the merge base of HEAD and origin/main, made on
demand by that commit's OWN capture_oracle.py in a detached worktree of it and kept under
TestResults/arch-oracle/<commit12>/ (blobs and manifest), where a later comparison against the same base finds it.
A committed baseline could describe only the tree it was recorded on, and GitHub's merge queue lands each pull
request on a tree no branch ever recorded (its group is built on every group queued ahead of it): two input-changing
landings queued together left two baselines, or one behind the other's inputs, and bounced (PB3107).

THE PARSE KIND (--parse; kb/Work PB2350; DESIGN-architecture-review.md §4.2, §4 item 3) compares the token streams
and parse-tree shapes of the same population instead: the oracle of every grammar and lexer wave, which shows its
IDENTICAL line (`=== PARSE-ORACLE: ...`) or explains every listed case. A base older than the parse kind has no
`capture_oracle.py --parse`, and its capture fails (exit 2, never a verdict).

THE PRESENTATION KIND (--presentation; kb/Work PB6856; the emit-tree plan's section 2): a capture also holds each case's TreeHash (the
emit tree's canonical dump) and RoslynIlHash (the decoded IL and metadata of the assembly of the same compile, without its PDB and MVID).
A reviewed change to the C# text with nothing else in it, a presentation re-base package, is neutral exactly when Roslyn compiles the old and
the new text to one IL: with --presentation a case whose C# differs and whose RoslynIlHash and TreeHash are unchanged is printed
`PRESENTATION <id>` and accepted, and every other difference (diagnostics, a changed tree, a changed IL) is still a difference. The verdict
is `=== ARCH-ORACLE: PRESENTATION-ONLY ...` (exit 0) when only such cases differ. The proof is the IL: a case whose RoslynIlHash is not a
SHA-256 on both sides (`-`/null, the compile wrote no assembly) has no IL to compare, so its C# change is reported `CSHARP <id>`, never
accepted. A baseline captured before the two hashes existed has nothing to prove it with: exit 2, never a verdict.

THE CONVERSION KIND (--conversion; kb/Work PB6871; the emit-tree plan's section 2): a family conversion package moves the tree (the family's
statements become nodes) and may move the C# text (the checker's rule B2 prints an explicit cast where the text had an implicit conversion),
and is neutral exactly when the IL is unchanged and the diagnostics are. With --conversion a case whose C# and/or tree differ, whose
diagnostics are equal and whose RoslynIlHash is a SHA-256 on both sides and equal is printed `CONVERTED <id>` and accepted; a case that
differs in nothing is IDENTICAL. A changed diagnostic stream or IL is still `DIAGNOSTICS`/`IL`, and a moved case with no real IL hash on
both sides (`-`/null, a placeholder) has no IL to prove it by: it is printed with `NOIL <id>` and is a difference, never accepted. The
conversion names its families (`--families Move`, comma-separated EmitFamily names, required): a case whose tree moved must hold a node of one
of them (the new capture's families column, the census of the tree's origins), else it is `NOFAMILY <id>` and a difference, so a tree that moved
for any other reason cannot hide in the conversion's count. The verdict is `=== ARCH-ORACLE: CONVERSION ...` (exit 0) when every difference is a
conversion. A baseline with no hashes, or a new capture with no families column: exit 2.

USAGE
  python scripts/arch/compare_oracle.py [--parse] [--presentation | --conversion --families F[,F...]] [--base REV] [--diff] [--no-build] [--jobs N]
  python scripts/arch/compare_oracle.py <baseline-manifest> [<new-manifest>] [--diff] [--no-build] [--jobs N]

  --base REV           the commit to compare against (default: `git merge-base HEAD origin/main`), captured as above
  --parse              compare the token streams and parse trees (TestResults/arch-oracle-parse/), not the C#
  --presentation       accept a C# text change whose RoslynIlHash and TreeHash are unchanged (a presentation re-base package)
  --conversion         accept a moved tree and/or C# text whose RoslynIlHash and diagnostics are unchanged (a family conversion package)
  --families F[,F]     (--conversion) the converted families a moved tree must hold a node of, e.g. Move
  <baseline-manifest>  instead, an existing capture's TestResults/arch-oracle[-parse]/<label>/manifest.json (its kind
                       is the manifest's own; a new capture is made of the same kind)
  <new-manifest>       default: capture the current tree now (scripts/arch/capture_oracle.py, into TestResults/)
  --diff               print a unified diff of each differing case from the two captures' blob directories (the
                       directory each manifest sits in)

OUTPUT
  CSHARP <id>       the emitted C# differs
  DIAGNOSTICS <id>  the diagnostic stream differs
  TREE <id>         the emit tree's dump differs (when both captures hold the hash)
  IL <id>           the assembly's decoded IL differs (when both captures hold the hash)
  PRESENTATION <id> (--presentation) only the C# text differs, the IL and the tree do not, and both sides hold a real IL hash: accepted
  CONVERTED <id>    (--conversion) the tree and/or the C# differ, the IL and diagnostics do not, and both sides hold a real IL hash: accepted
  NOIL <id>         (--conversion) a moved case with no real IL hash on one side or both: the change cannot be proved neutral, a difference
  NOFAMILY <id>     (--conversion) the tree moved and holds no node of the named families: not this package's change, a difference
  TOKENS <id>       (--parse) a token stream differs
  TREES <id>        (--parse) a parse tree's shape differs
  ADDED <id>        only the new capture has the case (a golden the change adds)
  REMOVED <id>      only the baseline has it
  === ARCH-ORACLE: IDENTICAL — N cases ...   or   === ARCH-ORACLE: DIFFERENT — k of N cases ...
  (=== PARSE-ORACLE: ... for --parse)
Exit status: 0 identical, 1 different, 2 usage error or a capture that could not be made (never "different").
"""
from __future__ import annotations

import argparse
import difflib
import gzip
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import capture_oracle  # noqa: E402  (the sibling script: one capture mechanism, never a second)
sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

DIFF_LINES_PER_CASE = 80
MAIN = "refs/remotes/origin/main"
# A RoslynIlHash that proves something: a SHA-256 of the decoded IL. A null (no assembly written) or any other value is no
# evidence, and --presentation never accepts a C# change on it (kb/Work PB6856, review R1-1).
IL_HASH = re.compile(r"[0-9a-f]{64}")

#: Per kind: the verdict line's name, and the observations of a manifest's row, each its label and blob suffix (None: the manifest holds
#: the hash only). A baseline older than an observation has a shorter row, and only the observations both rows hold are compared.
OBSERVED = {
    "emit": ("ARCH-ORACLE", (("CSHARP", ".g.cs"), ("DIAGNOSTICS", ".diag.txt"), ("TREE", None), ("IL", None))),
    "parse": ("PARSE-ORACLE", (("TOKENS", ".tokens.txt.gz"), ("TREES", ".trees.txt.gz"))),
}


def kind_of(data: dict) -> str:
    """A manifest's kind; one written before the parse kind existed names none and is an emit capture."""
    return data.get("kind", "emit")


def load(path: Path) -> dict:
    data = json.loads(path.read_text(encoding="utf-8"))
    if data.get("schema") != capture_oracle.SCHEMA:
        print(f"compare_oracle: {path} is schema {data.get('schema')}, expected {capture_oracle.SCHEMA}",
              file=sys.stderr)
        sys.exit(2)   # a usage error, never "different"
    return data


def resolve_base(rev: str | None) -> str:
    """The full sha of the commit to compare against: `rev`, or the merge base of HEAD and origin/main."""
    args = ["rev-parse", "--verify", "--quiet", f"{rev}^{{commit}}"] if rev else ["merge-base", "HEAD", MAIN]
    r = subprocess.run(["git", "-C", str(capture_oracle.REPO), *args], capture_output=True, text=True)
    if r.returncode != 0 or not r.stdout.strip():
        print(f"compare_oracle: cannot resolve the base ({rev or f'git merge-base HEAD {MAIN}'}): "
              f"{r.stderr.strip() or 'no such commit'}; pass --base <commit>", file=sys.stderr)
        sys.exit(2)
    return r.stdout.strip()


def capture_commit(commit: str, kind: str = "emit") -> Path:
    """The manifest of `commit`'s capture of `kind`: the kept one under the kind's root (TestResults/arch-oracle[-parse]/
    <commit12>/) when it is that commit's clean capture, else a new one, made by the commit's OWN capture_oracle.py in a
    detached worktree of it (its host, its population, its row sources) and kept there with its blobs. Exits 2 when no
    capture can be made."""
    root = capture_oracle.KINDS[kind][0]
    target = root / commit[:12]
    kept = target / "manifest.json"
    if kept.is_file():
        data = load(kept)
        if data.get("commit") == commit and data.get("dirty") is False and kind_of(data) == kind:
            print(f"compare_oracle: the baseline is the kept capture of {commit[:12]} ({kept.parent.as_posix()})")
            return kept
    print(f"compare_oracle: capturing the baseline {commit[:12]} in a detached worktree ...", flush=True)
    with tempfile.TemporaryDirectory(prefix="arch-oracle-baseline-", ignore_cleanup_errors=True) as scratch:
        tree = Path(scratch) / "tree"
        capture_oracle.git("worktree", "add", "--detach", str(tree), commit)
        try:
            r = subprocess.run([sys.executable, str(tree / "scripts" / "arch" / "capture_oracle.py"),
                                *(["--parse"] if kind == "parse" else [])], cwd=tree,
                               env=capture_oracle.oracle_environment())
            captured = tree / root.relative_to(capture_oracle.REPO) / commit[:12]
            if r.returncode != 0 or not (captured / "manifest.json").is_file():
                print(f"compare_oracle: capturing the baseline {commit[:12]} failed (exit {r.returncode}); nothing to "
                      "compare against", file=sys.stderr)
                sys.exit(2)
            if target.exists():
                shutil.rmtree(target)
            shutil.copytree(captured, target)
        finally:
            # No --force: the tree holds only ignored build and capture outputs, so a refusal means something else
            # wrote into it, and that is reported (the scratch directory itself is still cleaned up below).
            if subprocess.run(["git", "-C", str(capture_oracle.REPO), "worktree", "remove", str(tree)]).returncode:
                print(f"    (git refused to remove the baseline worktree {tree}; run `git worktree prune`)")
    return kept


def show_diff(case_id: str, suffix: str | None, old_dir: Path, new_dir: Path) -> None:
    if suffix is None:
        print("    (a hash only: the capture keeps no blob of it)")
        return

    def read(d: Path) -> list[str]:
        f = d / (case_id + suffix)
        if not f.exists():
            return []
        data = gzip.decompress(f.read_bytes()) if suffix.endswith(".gz") else f.read_bytes()
        return data.decode("utf-8").splitlines()

    shown = suffix.removesuffix(".gz")
    diff = list(difflib.unified_diff(read(old_dir), read(new_dir), "baseline/" + case_id + shown,
                                     "new/" + case_id + shown, lineterm="", n=2))
    if not diff:
        print("    (the two blobs are identical: a blob directory is stale for its manifest)")
    for line in diff[:DIFF_LINES_PER_CASE]:
        print("    " + line)
    if len(diff) > DIFF_LINES_PER_CASE:
        print(f"    ... {len(diff) - DIFF_LINES_PER_CASE} more diff lines")


def compare(baseline_path: Path, new_path: Path, show: bool, presentation: bool = False, conversion: bool = False,
            families: frozenset[str] = frozenset()) -> int:
    old, new = load(baseline_path), load(new_path)
    if kind_of(old) != kind_of(new):
        print(f"compare_oracle: the baseline is a {kind_of(old)} capture and the new one a {kind_of(new)} capture; "
              "compare two captures of one kind", file=sys.stderr)
        return 2
    verdict, observed = OBSERVED[kind_of(old)]
    old_cases, new_cases = old["cases"], new["cases"]
    old_dir, new_dir = baseline_path.parent, new_path.parent   # a capture's blobs sit beside its manifest
    if presentation or conversion:
        hashed = len(observed)
        if kind_of(old) != "emit" or any(len(row) < hashed for cases in (old_cases, new_cases) for row in cases.values()):
            print(f"compare_oracle: --{'presentation' if presentation else 'conversion'} needs two emit captures that both hold TreeHash and RoslynIlHash "
                  "(kb/Work PB6856); a capture made before them cannot prove a C# change neutral", file=sys.stderr)
            return 2
        if conversion and any(len(row) <= hashed for row in new_cases.values()):
            print("compare_oracle: --conversion --families needs a new capture that holds each case's families (the host's seventh column); "
                  "capture the new side with this tree's host (kb/Work PB6871)", file=sys.stderr)
            return 2
    differing = presentational = converted = 0
    for case_id in sorted(old_cases.keys() | new_cases.keys()):
        if case_id not in new_cases:
            print(f"REMOVED {case_id}")
        elif case_id not in old_cases:
            print(f"ADDED {case_id}")
        else:
            # Only the observed columns: a row may carry metadata beyond them (the families of a tree), which is no observation of the program.
            pairs = list(zip(old_cases[case_id], new_cases[case_id]))[:len(observed)]
            if all(a == b for a, b in pairs):
                continue
            differences = [(label, suffix) for (label, suffix), (a, b) in zip(observed, pairs) if a != b]
            if conversion and {label for label, _ in differences} <= {"CSHARP", "TREE"}:
                if "TREE" in {label for label, _ in differences} and not families & set(str(new_cases[case_id][hashed]).split(",")):
                    print(f"NOFAMILY {case_id}")   # the tree moved, and no node of the converted families is in it
                elif all(isinstance(row[hashed - 1], str) and IL_HASH.fullmatch(row[hashed - 1]) for row in (old_cases[case_id], new_cases[case_id])):
                    print(f"CONVERTED {case_id}")   # the tree and/or the C# moved; the diagnostics and the Roslyn IL did not
                    if show:
                        show_diff(case_id, ".g.cs", old_dir, new_dir)
                    converted += 1
                    continue
                else:
                    print(f"NOIL {case_id}")
            if presentation and [label for label, _ in differences] == ["CSHARP"] and all(
                    isinstance(row[hashed - 1], str) and IL_HASH.fullmatch(row[hashed - 1]) for row in (old_cases[case_id], new_cases[case_id])):
                print(f"PRESENTATION {case_id}")   # the C# text changed and the tree and the Roslyn IL did not
                if show:
                    show_diff(case_id, ".g.cs", old_dir, new_dir)
                presentational += 1
                continue
            for label, suffix in differences:
                print(f"{label} {case_id}")
                if show:
                    show_diff(case_id, suffix, old_dir, new_dir)
        differing += 1
    total = len(old_cases.keys() | new_cases.keys())
    sides = f"baseline {old['commit'][:12]}{'-dirty' if old['dirty'] else ''}, " \
            f"new {new['commit'][:12]}{'-dirty' if new['dirty'] else ''}"
    if differing:
        print(f"=== {verdict}: DIFFERENT — {differing} of {total} cases differ ({sides}) ===")
        return 1
    if converted:
        print(f"=== {verdict}: CONVERSION — {converted} of {total} cases moved their tree and/or C# text and nothing else: "
              f"the Roslyn IL and the diagnostics are identical ({sides}) ===")
        return 0
    if presentational:
        print(f"=== {verdict}: PRESENTATION-ONLY — {presentational} of {total} cases changed their C# text and nothing "
              f"else: the Roslyn IL and the emit tree are identical ({sides}) ===")
        return 0
    print(f"=== {verdict}: IDENTICAL — {total} cases ({sides}) ===")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("baseline", nargs="?", type=Path, help="an existing capture's manifest.json (instead of --base)")
    parser.add_argument("new", nargs="?", type=Path, help="default: capture the current tree now")
    parser.add_argument("--base", help="the commit to compare against (default: the merge base with origin/main)")
    parser.add_argument("--parse", action="store_true",
                        help="compare the token streams and parse-tree shapes (the grammar waves' oracle)")
    parser.add_argument("--presentation", action="store_true",
                        help="accept a C# text change whose Roslyn IL and emit tree are unchanged (a presentation re-base package)")
    parser.add_argument("--conversion", action="store_true",
                        help="accept a moved tree and/or C# text whose Roslyn IL and diagnostics are unchanged (a family conversion package)")
    parser.add_argument("--families", help="(--conversion) the converted EmitFamily names, comma-separated: a moved tree must hold a node of one")
    parser.add_argument("--diff", action="store_true", help="print a unified diff of each differing case")
    parser.add_argument("--no-build", action="store_true", help="capture with the already-built host")
    parser.add_argument("--jobs", type=int, help="parallel compiles for the capture")
    args = parser.parse_args()
    if args.baseline and args.base:
        parser.error("name the baseline once: a capture's manifest or --base, not both")
    for p in (args.baseline, args.new):
        if p is not None and (p.name != "manifest.json" or not p.is_file()):
            print(f"compare_oracle: {p} is not a capture's manifest.json (its blobs sit beside it)", file=sys.stderr)
            return 2
    # A named baseline manifest carries its own kind, and the new capture is made of the same one.
    if args.presentation and args.parse:
        parser.error("--presentation compares emit captures; it is not a --parse option")
    if bool(args.families) != args.conversion:
        parser.error("--conversion names its converted families with --families, and --families is a --conversion option")
    if args.conversion and (args.parse or args.presentation):
        parser.error("--conversion compares emit captures and excludes --presentation and --parse")
    kind = kind_of(load(args.baseline)) if args.baseline else ("parse" if args.parse else "emit")
    if args.parse and kind != "parse":
        print(f"compare_oracle: --parse names a parse comparison, and {args.baseline} is an emit capture", file=sys.stderr)
        return 2
    try:
        baseline = args.baseline or capture_commit(resolve_base(args.base), kind)
        new = args.new or capture_oracle.capture(build=not args.no_build, jobs=args.jobs, kind=kind)
    except (SystemExit, subprocess.CalledProcessError) as e:
        # capture_oracle stops with sys.exit(<message>), whose status is 1, and 1 means DIFFERENT here: a capture that
        # could not be made is exit 2, never a verdict.
        if isinstance(e, SystemExit) and e.code in (0, 2, None):
            raise
        print(f"compare_oracle: no capture to compare ({e}); NOT RUN", file=sys.stderr)
        return 2
    return compare(baseline, new, args.diff, args.presentation, args.conversion,
                   frozenset(args.families.split(",")) if args.families else frozenset())


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
