#!/usr/bin/env python3
"""The drift test of ONE WRITER OF EVERY ALERT and ONE ENVIRONMENT OF AN ACCOUNT (DESIGN-pipeline.md 5.9): no live tool
but scripts/pipeline/owner.py writes an alert into an account's mailbox, or sets the account a process runs as.

THE DETECTION, over every tracked live tool under scripts/ that is no self-test (a file under a `selftests/` tree, a
`test_*` file, and in Python every function whose name says it is a self-test):
  ALERT     a Python function that calls `mailbox.send` (the mailbox's own writer is the store, mailbox.py, which is
            out of scope), or a PowerShell or shell line that runs `mailbox.py … send`;
  ACCOUNT   a Python function that writes the variable naming the account's config directory (`CLAUDE_CONFIG_DIR`, or
            `account.ENV` by name) into an environment (a subscript store, a dict key, a `pop` or `setdefault`), or a
            PowerShell or shell line that sets or removes it.
The owner of both is owner.py (`alert_lane`, `account_env`); account.py, the one resolver of the config directory, reads
it and writes none. `OTHER_WRITERS` names each other writer with its reason, which begins "session start: " (a person's
attended session started as an account, no job of the pipeline) or "retired loop: " (the supervisor of the loop, which
section 10 deletes with its units). A write it does not name is a finding; so is an entry that names no write.
Run: python scripts/pipeline/cli.py run --cases selftest:scripts/selftests/pipeline/owner/test_drift.py"""
from __future__ import annotations

import ast
import re
import sys

import live_tools
import scratch_repo
import selftest_cases
from standard_streams import ensure_utf8

REPO = selftest_cases.REPO

OWNER = "scripts/pipeline/owner.py"
STORE = "scripts/orchestrator/mailbox.py"
RESOLVER = "scripts/orchestrator/account.py"
VAR = "CLAUDE_CONFIG_DIR"
REASON = re.compile(r"^(session start|retired loop): \S")
TEXT_ALERT = re.compile(r"mailbox\.py\W[^#]*\bsend\b")
TEXT_ACCOUNT = re.compile(rf"(?:\$env:{VAR}\s*=|Env:{VAR}\b|Environment\['{VAR}'\]|\bexport\s+{VAR}=|\bunset\s+{VAR}\b)")

OTHER_WRITERS: dict[tuple[str, str], str] = {
    ("scripts/start-session.ps1", "ACCOUNT"):
        "session start: a person starts an attended session as an account (exactly that account's config directory, "
        "or none for the default); no job of the pipeline",
    ("scripts/orchestrator/orchestrate.ps1", "ACCOUNT"):
        "retired loop: the supervisor exports its account to its units; section 10 deletes the loop and its units",
}


def _self_test_name(name: str) -> bool:
    return "self_test" in name or "selftest" in name


def _own_nodes(fn: ast.AST):
    stack = list(ast.iter_child_nodes(fn))
    while stack:
        n = stack.pop()
        yield n
        if not isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef, ast.Lambda)):
            stack.extend(ast.iter_child_nodes(n))


def _is_var(node: ast.AST | None) -> bool:
    """The account variable by value or by name (`account.ENV`)."""
    return (isinstance(node, ast.Constant) and node.value == VAR) or (
        isinstance(node, ast.Attribute) and node.attr == "ENV" and isinstance(node.value, ast.Name)
        and node.value.id == "account")


def _python_kinds(nodes) -> set[str]:
    kinds = set()
    for n in nodes:
        if isinstance(n, ast.Call) and isinstance(n.func, ast.Attribute):
            f = n.func
            if f.attr == "send" and isinstance(f.value, ast.Name) and f.value.id == "mailbox":
                kinds.add("ALERT")
            if f.attr in ("pop", "setdefault", "update") and n.args and _is_var(n.args[0]):
                kinds.add("ACCOUNT")
        if isinstance(n, ast.Subscript) and isinstance(n.ctx, (ast.Store, ast.Del)) and _is_var(n.slice):
            kinds.add("ACCOUNT")
        if isinstance(n, ast.Dict) and any(_is_var(k) for k in n.keys):
            kinds.add("ACCOUNT")
    return kinds


def _python_writes(rel: str, source: str) -> dict[tuple[str, str], list[str]]:
    """{(rel, KIND): [functions]} of `source` (module doc)."""
    out: dict[tuple[str, str], list[str]] = {}

    def walk(node: ast.AST, stack: list[str]) -> None:
        for ch in ast.iter_child_nodes(node):
            if isinstance(ch, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                if _self_test_name(ch.name) or ch.name.startswith("_self_test"):
                    continue
                q = [*stack, ch.name]
                if not isinstance(ch, ast.ClassDef):
                    for kind in _python_kinds(_own_nodes(ch)):
                        out.setdefault((rel, kind), []).append(".".join(q))
                walk(ch, q)
            else:
                walk(ch, stack)

    walk(ast.parse(source), [])
    return out


def _text_writes(rel: str, source: str) -> dict[tuple[str, str], list[str]]:
    out: dict[tuple[str, str], list[str]] = {}
    for line in source.splitlines():
        if line.lstrip().startswith("#"):
            continue
        for kind, pattern in (("ALERT", TEXT_ALERT), ("ACCOUNT", TEXT_ACCOUNT)):
            if pattern.search(line):
                out.setdefault((rel, kind), []).append(line.strip()[:120])
    return out


def _in_scope(rel: str) -> bool:
    name = rel.rsplit("/", 1)[-1]
    return (rel.startswith("scripts/") and rel.endswith((".py", ".ps1", ".psm1", ".sh")) and "/selftests/" not in rel
            and "/testdata/" not in rel and not name.startswith("test_") and rel not in (OWNER, STORE))


def _tree_writes() -> dict[tuple[str, str], list[str]]:
    out: dict[tuple[str, str], list[str]] = {}
    for rel in live_tools.tracked(REPO, (".py", ".ps1", ".psm1", ".sh"), scratch_repo.git_env()):
        if rel and _in_scope(rel):
            source = (REPO / rel).read_text(encoding="utf-8")
            out.update(_python_writes(rel, source) if rel.endswith(".py") else _text_writes(rel, source))
    return out


def _findings(found: dict[tuple[str, str], list[str]], declared: dict[tuple[str, str], str]) -> list[str]:
    owner_of = {"ALERT": f"{OWNER}#alert_lane", "ACCOUNT": f"{OWNER}#account_env"}
    bad = [f"{f} writes {'an alert' if k == 'ALERT' else 'the account a process runs as'} outside {owner_of[k]}: "
           f"{'; '.join(where)}" for (f, k), where in sorted(found.items()) if (f, k) not in declared]
    bad += [f"OTHER_WRITERS names {f} {k}, which writes none: delete the entry"
            for (f, k) in sorted(declared) if (f, k) not in found]
    bad += [f"OTHER_WRITERS {f} {k}: its reason is of neither form ({why!r})"
            for (f, k), why in sorted(declared.items()) if not REASON.match(why)]
    return bad


def case_010_no_live_tool_but_owner_py_writes_an_alert_or_sets_an_account(expect):
    found = _tree_writes()
    expect.equal("every alert and every account a process runs as is written by owner.py, or declared",
                 _findings(found, OTHER_WRITERS), [])
    own = _python_writes(OWNER, (REPO / OWNER).read_text(encoding="utf-8"))
    expect.equal("and owner.py itself writes both, each in its one function",
                 own, {(OWNER, "ALERT"): ["alert_lane"], (OWNER, "ACCOUNT"): ["account_env"]})


def case_020_the_detection_sees_each_form_and_passes_reads(expect):
    src = '''
import mailbox, account, os
def tell(cdir):
    mailbox.send(cdir, to="operator", kind="info", subject="s", body="b", refs=["r"])
def as_account(env, d):
    env[account.ENV] = d
def drop(env):
    env.pop("CLAUDE_CONFIG_DIR", None)
def spawn(d):
    return {"CLAUDE_CONFIG_DIR": d}
def read(env):
    return env.get(account.ENV), mailbox.listing(".", "operator")
def self_test():
    mailbox.send(".", to="x", kind="info", subject="s", body="b", refs=[])
'''
    expect.equal("a send, a store, a pop and a dict key are writes; a read, a listing and a self-test are not",
                 _python_writes("scripts/x.py", src),
                 {("scripts/x.py", "ALERT"): ["tell"], ("scripts/x.py", "ACCOUNT"): ["as_account", "drop", "spawn"]})
    ps = ("$env:CLAUDE_CONFIG_DIR = $d\n# $env:CLAUDE_CONFIG_DIR = 'in a comment'\n"
          "python mailbox.py --coord $c send --to account\nWrite-Host $env:CLAUDE_CONFIG_DIR\n")
    expect.equal("a PowerShell set and a mailbox send are writes; a comment and a read are not",
                 sorted(_text_writes("scripts/x.ps1", ps)), [("scripts/x.ps1", "ACCOUNT"), ("scripts/x.ps1", "ALERT")])
    expect.equal("an undeclared write, a declaration that names nothing and a reason of another form are findings",
                 len(_findings({("a.py", "ALERT"): ["f"]}, {("b.py", "ACCOUNT"): "it is fine"})), 3)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
