#!/usr/bin/env python3
"""Cases of scripts/pipeline/job_step.py (DESIGN-pipeline.md 5.8, the duties S06 and L18): the admission refuses a job whose
account cannot be read, another account's job and a frontier tier with no approval, in that order, and admits the rest;
a job runs in its owning account's environment and in none of the session's; the context of a stream-json log is its newest assistant turn's; a start past its deadline is STALLED and an
agent past its context cap CONTEXT; a resume is a fresh agent (a new session id, never `--resume`). The drift test: no
live tool but job_step.py composes an agent's command, and none resumes an agent's session.
Run: python scripts/pipeline/cli.py run --cases selftest:scripts/selftests/pipeline/job_step/test_job_step.py"""
from __future__ import annotations

import ast
import json
import sys

import live_tools
import scratch_repo
import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

selftest_cases.subject(__file__)   # scripts/pipeline/job_step.py: its directory on the path
from pipeline import job_step, models, owner  # noqa: E402

REPO = selftest_cases.REPO
OWNER = "scripts/pipeline/job_step.py"


#: A config directory the coordination directory's `operator-session.json` names: a process with it runs as `operator`.
OP_DIR = "C:/cfg/acct2"


def _coord(name: str):
    cdir = scratch_dir(name) / "coord"
    cdir.mkdir(parents=True)
    (cdir / "operator-session.json").write_text(json.dumps({"config_dir": OP_DIR}), encoding="utf-8", newline="\n")
    return cdir


AS_OP = {"CLAUDE_CONFIG_DIR": OP_DIR, "PATH": "p"}
AS_MY = {"PATH": "p"}


def _refused(fn) -> str:
    try:
        fn()
    except job_step.Refused as exc:
        return str(exc)
    return ""


def case_010_the_admission_refuses_in_order_and_admits_the_rest(expect):
    cdir = _coord("job-admit-")
    fable = job_step.claude_argv(["claude"], "cobol-finisher", "m", "fable")
    plain = job_step.claude_argv(["claude"], "cobol-finisher", "m")
    said = {
        "unknown": _refused(lambda: job_step.admit(cdir, "j", None, plain, AS_MY)),
        "other": _refused(lambda: job_step.admit(cdir, "j", "operator", plain, AS_MY)),
        "model": _refused(lambda: job_step.admit(cdir, "j", "mythos", fable, AS_MY)),
        "plain": _refused(lambda: job_step.admit(cdir, "j", "mythos", plain, AS_MY)),
        "own": _refused(lambda: job_step.admit(cdir, "j", "operator", plain, AS_OP)),
    }
    expect.equal("OWNER UNKNOWN, another account's job, no approval; a plain command of the starter's own account admitted",
                 {k: (owner.OWNER_UNKNOWN in v, "only its own account" in v, "approval" in v, v == "")
                  for k, v in said.items()},
                 {"unknown": (True, False, False, False), "other": (False, True, False, False),
                  "model": (False, False, True, False), "plain": (False, False, False, True),
                  "own": (False, False, False, True)})
    models.approve(cdir, "j", "fable", "yes, this one", "operator")
    expect.equal("with the owner's approval of this job the frontier command is admitted, and the approval consumed",
                 (_refused(lambda: job_step.admit(cdir, "j", "mythos", fable, AS_MY)),
                  [s.consumed is not None for s in models.standing(cdir)]), ("", [True]))


def case_020_a_job_runs_in_its_owning_account_s_environment(expect):
    cdir = _coord("job-env-")
    session = {"CLAUDECODE": "1", "CLAUDE_PID": "7", "CLAUDE_CODE_SESSION_ID": "s"}
    op = job_step.environment(cdir, "operator", {**AS_OP, **session})
    expect.equal("the operator's runner keeps its account's config directory and drops every session variable",
                 (op.get("CLAUDE_CONFIG_DIR"), sorted(k for k in session if k in op and op[k] == session[k]), op.get("PATH")),
                 (OP_DIR, [], "p"))
    expect("a runner of another account starts no agent",
           "not the job's" in _refused(lambda: job_step.environment(cdir, "operator", AS_MY)))
    expect("nor does a job no account owns", bool(_refused(lambda: job_step.environment(cdir, None, AS_OP))))
    expect.equal("the account's environment as the landing driver makes it is an environment of that account",
                 owner.mine(cdir, owner.account_env(type("A", (), {"child_config_dir": OP_DIR})(), {"PATH": "p"}, {})),
                 "operator")


def case_030_the_context_and_the_deadline(expect):
    d = scratch_dir("job-context-")
    log = d / "job.log"
    turn = lambda n: json.dumps({"type": "assistant", "message": {"usage": {  # noqa: E731
        "input_tokens": n, "cache_creation_input_tokens": 10, "cache_read_input_tokens": 100, "output_tokens": 5}}})
    log.write_text("\n".join(["jobs: started", turn(1000), json.dumps({"type": "user"}), turn(2000), "not json {"]) + "\n",
                   encoding="utf-8", newline="\n")
    expect.equal("the newest assistant turn's input, cache and output tokens", job_step.context_used(log), 2115)
    expect.equal("no turn: None", job_step.context_used(d / "absent.log"), None)
    expect.equal("past the deadline STALLED; past the cap CONTEXT; within both None",
                 (job_step.ended_by(10, 0.0, 601.0, log), job_step.ended_by(10, 0.0, 60.0, log, cap=2000),
                  job_step.ended_by(10, 0.0, 60.0, log, cap=5000), job_step.ended_by(None, 0.0, 10 ** 6, None)),
                 (job_step.STALLED, job_step.CONTEXT, None, None))


def case_040_a_resume_is_a_fresh_agent(expect):
    argv = job_step.claude_argv(["claude"], "cobol-finisher", "m")
    first, again = job_step.resume_argv(argv, 0), job_step.resume_argv(argv, 1)
    sid = lambda a: a[a.index("--session-id") + 1]  # noqa: E731
    expect.equal("the first start is the command as registered; a resume a new session id and no --resume",
                 (first == argv, sid(again) != sid(argv), "--resume" in again, len(again) == len(argv)),
                 (True, True, False, True))
    text = job_step.preamble("j", "conflict", "b", "wt", "h" * 40, 1, 2, ["abc fix"], True, False)
    expect("the preamble tells the fresh agent the commits and to continue from the last",
           "fresh agent" in text and "- abc fix" in text and "Continue from here, the job's last commit" in text, text)


def _composes(fn: ast.AST) -> list[str]:
    strings = {n.value for n in ast.walk(fn) if isinstance(n, ast.Constant) and isinstance(n.value, str)}
    found = []
    if {"--agent", "--permission-mode"} <= strings:
        found.append("composes an agent's command")
    if "--resume" in strings:
        found.append("resumes an agent's session")
    return found


def _tree(rel: str, source: str) -> dict[str, list[str]]:
    return {f"{rel}#{n.name}": how for n in ast.walk(ast.parse(source))
            if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)) and "self_test" not in n.name
            and (how := _composes(n))}


def case_050_no_live_tool_but_job_py_composes_an_agent_s_command(expect):
    found: dict[str, list[str]] = {}
    for rel in live_tools.tracked(REPO, (".py",), scratch_repo.git_env()):
        name = rel.rsplit("/", 1)[-1]
        if rel.startswith("scripts/") and "/selftests/" not in rel and not name.startswith("test_") and rel != OWNER:
            found.update(_tree(rel, (REPO / rel).read_text(encoding="utf-8")))
    expect.equal("every agent command is job_step.claude_argv's, and no tool resumes a session", found, {})
    expect.equal("the detection sees both",
                 sorted(_tree("x.py", "def a():\n    return ['-p', '--agent', 'r', '--permission-mode', 'm']\n"
                                      "def b(i):\n    return ['--resume', i]\n")), ["x.py#a", "x.py#b"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
