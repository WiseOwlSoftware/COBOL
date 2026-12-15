#!/usr/bin/env python3
"""The drift test of ONE OWNER OF A WORKTREE (DESIGN-pipeline.md 5.5): no tool but scripts/pipeline/worktree_lease.py
writes a lock that says who owns a worktree, unless `OTHER_LOCKS` names it with the reason it is no worktree's owner.

THE DETECTION (`_writes`), over every tracked live tool under scripts/ that is no self-test (a file under a `selftests/`
tree, a `test_*` file, and in Python every function whose name says it is a self-test plant scratch fixtures): a
Python function, or a PowerShell or shell file, WRITES A WORKTREE LOCK when its own body
  (1) holds git's worktree lock arguments: `worktree` beside `lock` or `unlock`, or `--lock` (a worktree added locked);
  (2) names git's worktree lock file `locked` beside a worktree's git directory (`worktrees` or a git-dir reader); or
  (3) names a lock file (`<name>.lock`) beside a worktree's own git directory (`--absolute-git-dir`, `--git-dir`): a
      second lock in the worktree, which is what the land lock (`cobol-land.lock`) was before the lease replaced it.
A lock in the coordination directory or in git's common directory (a lane's tick, the allocator, the governor's slots)
is no worktree's, and the detection does not read it.

THE DECLARATIONS (`OTHER_LOCKS`): (file, function or `*` for a non-Python file) -> the reason, which begins
  "other lock: "   the lock is of something else than a worktree's owner (a gate run's identity), with what it is.
A write `OTHER_LOCKS` does not name is a finding; so is an entry that names no write, and a reason of another form.
Run: python scripts/pipeline/cli.py run --cases selftest:scripts/selftests/pipeline/worktree_lease/test_drift.py"""
from __future__ import annotations

import ast
import re
import sys
from collections.abc import Iterator

import live_tools
import scratch_repo
import selftest_cases
from standard_streams import ensure_utf8

REPO = selftest_cases.REPO

#: The one owner of a worktree's lock.
OWNER = "scripts/pipeline/worktree_lease.py"
GIT_DIR_READERS = frozenset({"--absolute-git-dir", "--git-dir"})
LOCK_FILE = re.compile(r"^[A-Za-z0-9_.-]+\.lock$")
REASON = re.compile(r"^other lock: \S")
#: The text forms of (1) to (3) in a PowerShell or shell file.
TEXT_WRITES = (re.compile(r"\bworktree\W+(?:un)?lock\b"), re.compile(r"(?<![\w-])--lock\b"),
               re.compile(r"worktrees[/\\]+[^\s'\"]*[/\\]+locked\b"),
               re.compile(r"--(?:absolute-)?git-dir\b.*\b[\w.-]+\.lock\b"))

OTHER_LOCKS: dict[tuple[str, str], str] = {
    ("scripts/gate_host.py", "Host.lock_path"):
        "other lock: a gate run's lock (`cobol-gate.lock`): it names the run directory a live gate writes "
        "(gate_runs.live_gate, the await and the landing's exit 12 read it) and orders the gates of a checkout that has "
        "no lease (the main checkout); a gate's ownership of a linked worktree is its `gate` lease",
}


def _self_test_name(name: str) -> bool:
    return "self_test" in name or "selftest" in name


def _own_nodes(fn: ast.AST) -> Iterator[ast.AST]:
    """Every node of `fn`'s own body: a nested function or class is its own."""
    stack = list(ast.iter_child_nodes(fn))
    while stack:
        n = stack.pop()
        yield n
        if not isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef, ast.Lambda)):
            stack.extend(ast.iter_child_nodes(n))


def _mechanisms(strings: set[str]) -> list[str]:
    """How a body that holds `strings` writes a worktree lock (module doc), [] when it does not."""
    found = []
    if "worktree" in strings and strings & {"lock", "unlock"}:
        found.append("git worktree lock or unlock")
    if "--lock" in strings:
        found.append("git worktree add --lock")
    if "locked" in strings and ("worktrees" in strings or strings & GIT_DIR_READERS):
        found.append("the worktree's `locked` file")
    if strings & GIT_DIR_READERS and (names := sorted(s for s in strings if LOCK_FILE.match(s))):
        found.append(f"a lock file in the worktree's git directory ({', '.join(names)})")
    return found


def _module_strings(tree: ast.Module) -> dict[str, str]:
    """{name: value} of the module's own string constants (`LOCK_NAME = "cobol-gate.lock"`), which a function reads by
    name."""
    return {t.id: n.value.value for n in tree.body if isinstance(n, ast.Assign) and isinstance(n.value, ast.Constant)
            and isinstance(n.value.value, str) for t in n.targets if isinstance(t, ast.Name)}


def _python_writes(rel: str, source: str) -> dict[tuple[str, str], list[str]]:
    """{(rel, function): its mechanisms} of every function of `source` that writes a worktree lock (module doc)."""
    tree = ast.parse(source)
    consts = _module_strings(tree)
    out: dict[tuple[str, str], list[str]] = {}

    def walk(node: ast.AST, stack: list[str]) -> None:
        for ch in ast.iter_child_nodes(node):
            if isinstance(ch, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                if _self_test_name(ch.name):
                    continue
                q = [*stack, ch.name]
                if not isinstance(ch, ast.ClassDef):
                    own = list(_own_nodes(ch))
                    strings = {n.value for n in own if isinstance(n, ast.Constant) and isinstance(n.value, str)}
                    strings |= {consts[n.id] for n in own if isinstance(n, ast.Name) and n.id in consts}
                    if how := _mechanisms(strings):
                        out[(rel, ".".join(q))] = how
                walk(ch, q)
            else:
                walk(ch, stack)

    walk(tree, [])
    return out


def _text_writes(rel: str, source: str) -> dict[tuple[str, str], list[str]]:
    """{(rel, '*'): the matching lines} of a PowerShell or shell file that writes a worktree lock (module doc); comment
    lines are no write."""
    hits = [line.strip() for line in source.splitlines()
            if not line.lstrip().startswith("#") and any(p.search(line) for p in TEXT_WRITES)]
    return {(rel, "*"): hits} if hits else {}


def _in_scope(rel: str) -> bool:
    name = rel.rsplit("/", 1)[-1]
    return (rel.startswith("scripts/") and rel.endswith((".py", ".ps1", ".psm1", ".sh")) and "/selftests/" not in rel
            and not name.startswith("test_") and rel != OWNER)


def _tree_writes() -> dict[tuple[str, str], list[str]]:
    files = live_tools.tracked(REPO, (".py", ".ps1", ".psm1", ".sh"), scratch_repo.git_env())
    out: dict[tuple[str, str], list[str]] = {}
    for rel in files:
        if rel and _in_scope(rel):
            source = (REPO / rel).read_text(encoding="utf-8")
            out.update(_python_writes(rel, source) if rel.endswith(".py") else _text_writes(rel, source))
    return out


def _findings(found: dict[tuple[str, str], list[str]], declared: dict[tuple[str, str], str]) -> list[str]:
    bad = [f"{f}#{fn} writes a worktree lock ({'; '.join(how)}) outside {OWNER}: take the worktree's lease, or declare "
           f"it in OTHER_LOCKS with what it locks" for (f, fn), how in sorted(found.items()) if (f, fn) not in declared]
    bad += [f"OTHER_LOCKS names {f}#{fn}, which writes no worktree lock: delete the entry"
            for (f, fn) in sorted(declared) if (f, fn) not in found]
    bad += [f"OTHER_LOCKS's reason for {f}#{fn} does not begin 'other lock: '"
            for (f, fn), why in sorted(declared.items()) if not REASON.match(why)]
    return bad


def case_a_no_tool_but_the_lease_writes_a_worktree_lock(expect):
    expect.equal("every worktree lock written outside the lease model is declared as another lock, and every "
                 "declaration names one", _findings(_tree_writes(), OTHER_LOCKS), [])


def case_b_the_detection(expect):
    src = '''
LAND = "cobol-land.lock"

def land_lock_path(wt):
    return pathlib.Path(_git(wt, "rev-parse", "--absolute-git-dir").stdout.strip()) / LAND

def hold(wt):
    git("worktree", "lock", "--reason", "HELD by me", wt)

def free(wt):
    git("worktree", "unlock", wt)

def born(wt, reason):
    git("worktree", "add", "--lock", "--reason", reason, wt)

def write_locked(common, name):
    (common / "worktrees" / name / "locked").write_text("by hand")

def tick_lock(cdir):
    return cdir / "tick.lock"

def slots(common):
    return common / "cobol-gate-slots" / "1.lock"

def list_worktrees():
    return git("worktree", "list", "--porcelain")

def self_test():
    git("worktree", "lock", "--reason", "a fixture", "wt")
'''
    found = _python_writes("scripts/x.py", src)
    expect.equal("a git-dir lock file read through a module constant, a worktree lock, an unlock, a worktree added "
                 "locked and a written `locked` file are writes; a coordination lock, the governor's slots, a listing "
                 "and a self-test's fixture are not",
                 sorted(fn for _, fn in found), ["born", "free", "hold", "land_lock_path", "write_locked"])
    ps = "git worktree lock --reason 'HELD' $wt\n# git worktree unlock in a comment\n$x = 'tick.lock'\n"
    expect.equal("a PowerShell or shell line that locks a worktree is a write; a comment and a coordination lock are not",
                 _text_writes("scripts/x.ps1", ps), {("scripts/x.ps1", "*"): ["git worktree lock --reason 'HELD' $wt"]})
    expect.equal("an undeclared write, a declaration that names nothing and a reason of another form are findings",
                 len(_findings({("a.py", "f"): ["x"]}, {("b.py", "g"): "it is fine"})), 3)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
