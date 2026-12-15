#!/usr/bin/env python3
"""job_step.py — THE JOB STEP'S RULES: how an agent the pipeline dispatches for a subject starts, runs, ends and resumes
(DESIGN-pipeline.md 5.8; the duties S06, L18 and L37).

A JOB is one agent dispatched for one subject. The job record and the lanes' roles are `scripts/orchestrator/jobs.py`
(DESIGN-landing-pipeline.md section 8): it registers, claims, launches, runs and recovers every job. Each rule below is
the one this module states, and jobs.py calls it at the point named:

THE COMMAND (`claude_argv`). The one command of an agent: its role's definition (`--agent`: model, effort, hooks, turn
cap), the permission mode, no prompts, stream-json into the job's log, a fresh session id; `model` overrides the role's
model. Every lane and job builds its agent's command here.

THE ADMISSION (`admit`), before every start of a job's agent, the first start and every resume (`jobs.launch`), in this
order, each refusal a `Refused` with nothing started:
  1. the account: the job names the account lane that owns its subject (`Job.account`); OWNER UNKNOWN starts nothing;
  2. the starter is that account's: the process that starts it runs as the job's account (`owner.mine`), so no account
     starts another's job and spends its own quota on it;
  3. the model: a command of a frontier tier consumes the owner's approval naming this job (`models.require`).
The quota is read once per cycle of each account's lanes, before any of them dispatches or lands: the landing driver's
plan (`landing_driver.plan_lane`) observes a lane above the line, and an observing lane resumes, starts and lands
nothing; the review lane reads it again before its starts (`quota.check`). budget.py reads the telemetry sink, so the
reading is made once for a cycle's starts, never once per start.

THE ENVIRONMENT (`environment`). Every job of a subject runs with the owning account's environment: the landing driver
runs each account's lane steps in `owner.account_env` of that account (`CLAUDE_CONFIG_DIR` set to its config directory,
or unset for the default account), every job they start inherits it, and the runner checks it: a runner whose
environment is no environment of the job's account starts nothing, and none of the variables of a session that started
it reach the agent (`owner.step_env`), so the agent's tokens are its account's quota.

THE GOVERNED AGENT (`jobs.run_job` holds `capacity.hold("agent", …)` for the agent's life). The runner takes a slot of
the governor's agent class before it spawns the agent, so the agent and every process it starts run inside the
governed job object at BelowNormal under the host's CPU cap (DESIGN-pipeline.md 5.6), and at most the agent pool's cap
of agents run at once.

THE DEADLINE AND THE CONTEXT CAP (`ended_by`), read each poll of the runner: a start past its deadline (`deadline_min`
of the job, its role's ceiling) is ended STALLED; an agent whose context (the newest assistant turn's input, cache and
output tokens in its stream-json log, `context_used`) passed `CONTEXT_CAP_TOKENS` is ended CONTEXT. Either way the
runner ends its agent's process tree; the worktree keeps its commits, and the job is dead with no result.

THE RESUME FROM THE LAST COMMIT (`resume_argv`, `preamble`). A dead job's subject re-enters the stage that dispatched it
(`jobs.recover`), and the resume is A FRESH AGENT: the same command with a new session id, never the dead agent's
session resumed (a session that ended at its context cap has no room left, and one past its deadline nothing worth
keeping), under a preamble that names the job's commits since its start head and whether the tree is clean, so the new
agent continues from the job's last commit.

THE RESULT. A job returns a commit and a report (prose and a result file); the pipeline derives every field it decides
by itself: the head from the worktree at the end (`jobs.head_of`), a reviewer's verdict from its findings file, the
review stamp from the stage.
"""
from __future__ import annotations

import json
import os
import pathlib
import sys
import uuid
from collections.abc import Mapping, Sequence

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
for _p in (REPO / "scripts", REPO / "scripts" / "orchestrator"):
    if str(_p) not in sys.path:
        sys.path.append(str(_p))

from pipeline import models, owner  # noqa: E402

#: Who ended a start other than its agent's own exit: the runner past the job's deadline, or past its context cap.
STALLED, CONTEXT = "STALLED", "CONTEXT"
#: The context, in tokens, past which the runner ends a job's agent: the 200,000-token window of the agents' models less
#: the room a turn's output and the harness's own compaction need. Its fit to the agents' measured use is section 11's.
CONTEXT_CAP_TOKENS = 160_000
#: The bytes of a job's log `context_used` reads from its end: the newest assistant turn's line is near it.
LOG_TAIL_BYTES = 512 * 1024
#: The usage fields of one assistant turn whose sum is the context it read and wrote.
CONTEXT_FIELDS = ("input_tokens", "cache_creation_input_tokens", "cache_read_input_tokens", "output_tokens")


class Refused(Exception):
    """A start the admission refused (module doc, THE ADMISSION): nothing was started."""


def claude_argv(claude: Sequence[str], agent: str, mode: str, model: str | None = None) -> list[str]:
    """THE COMMAND (module doc): the headless session of one agent (`.claude/agents/<agent>.md`), the prompt on stdin."""
    return [*claude, "-p", "--agent", agent, *(["--model", model] if model else []), "--permission-mode", mode,
            "--permission-prompts", "none", "--output-format", "stream-json", "--verbose", "--session-id",
            str(uuid.uuid4())]


def resume_argv(argv: Sequence[str], resumes: int) -> list[str]:
    """THE RESUME FROM THE LAST COMMIT (module doc): the command of a start after the first is the same command with a
    fresh session id, never the dead agent's session; the first start's is the command as registered."""
    out = list(argv)
    if resumes and "--session-id" in out[:-1]:
        out[out.index("--session-id") + 1] = str(uuid.uuid4())
    return out


def preamble(job_id: str, role: str, subject: str, worktree: str | None, head: str | None, resumes: int,
             resume_max: int, commits: Sequence[str], clean: bool, ends_at_exit: bool) -> str:
    """What the lane writes above a resumed job's brief: the fresh agent is told the job's commits since its start head
    and the tree's state, so it continues from the last commit. A job whose exit is its result ends as its brief says;
    any other returns through `jobs.py finish`."""
    done = "\n".join(f"- {c}" for c in commits) or "- none"
    back = ("End as the brief below says, with its result line: your end is your result, and the lane reads it."
            if ends_at_exit else
            f"Return DONE or BLOCKED through `jobs.py finish {job_id}`; the lane writes the report's head, status and gate "
            "line.")
    return (f"RESUMED BY THE LANE (resume {resumes} of {resume_max}): the agent of job {job_id} ({role} of {subject}) "
            f"ended with no result. You are a fresh agent. Its worktree {worktree} holds these commits since "
            f"{head or '?'}:\n{done}\nThe tree is {'clean' if clean else 'NOT clean: read `git status` first'}. Continue "
            f"from here, the job's last commit; do not redo a commit above. {back}\n\n")


def admit(cdir: pathlib.Path, job_id: str, account: str | None, argv: Sequence[str],
          env: Mapping[str, str] | None = None) -> None:
    """THE ADMISSION (module doc): Refused, naming why, unless the job's account can be read, the starter (its
    environment `env`, None: this process's) runs as that account, and a frontier tier's approval is consumed for it."""
    if account is None:
        raise Refused(f"job {job_id}: {owner.OWNER_UNKNOWN}: no account owns its subject, so nothing of either account "
                      f"starts it; {owner.REMEDY}")
    if (me := owner.mine(cdir, env)) != account:
        raise Refused(f"job {job_id} is the `{account}` account's, and this process runs as `{me}`: only its own "
                      "account's lanes start it")
    try:
        models.require(cdir, job_id, argv)
    except models.NotApproved as exc:
        raise Refused(str(exc)) from exc


def environment(cdir: pathlib.Path, account: str | None, base: Mapping[str, str] | None = None) -> dict[str, str]:
    """THE ENVIRONMENT (module doc) of a job of the account lane `account`, from the runner's own `base` (None: this
    process's): the account's environment, with no variable of a session (`owner.step_env`). Refused when `base` is no
    environment of that account."""
    base = dict(os.environ if base is None else base)
    me = owner.mine(cdir, base)
    if account is None or me != account:
        raise Refused(f"the runner's environment is the `{me}` account's, not the job's "
                      f"(`{account}`): it starts no agent")
    return owner.step_env(base, owner.host_env())


def context_used(log: pathlib.Path) -> int | None:
    """The context of the newest assistant turn in the stream-json `log` (the sum of CONTEXT_FIELDS of its usage), or
    None when the log's tail holds no such turn."""
    try:
        with open(log, "rb") as fh:
            fh.seek(0, os.SEEK_END)
            size = fh.tell()
            fh.seek(max(0, size - LOG_TAIL_BYTES))
            tail = fh.read().decode("utf-8", errors="replace")
    except OSError:
        return None
    for line in reversed(tail.splitlines()):
        line = line.strip()
        if not line.startswith("{") or '"usage"' not in line:
            continue
        try:
            rec = json.loads(line)
        except ValueError:
            continue
        usage = (rec.get("message") or {}).get("usage") if rec.get("type") == "assistant" else None
        if isinstance(usage, dict):
            return sum(int(usage.get(f) or 0) for f in CONTEXT_FIELDS)
    return None


def ended_by(deadline_min: int | None, started: float, now: float, log: pathlib.Path | None,
             cap: int = CONTEXT_CAP_TOKENS) -> str | None:
    """THE DEADLINE AND THE CONTEXT CAP (module doc): STALLED past the deadline, CONTEXT past the cap, else None."""
    if deadline_min and now - started > deadline_min * 60:
        return STALLED
    if log is not None and (used := context_used(log)) is not None and used > cap:
        return CONTEXT
    return None
