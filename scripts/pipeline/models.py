#!/usr/bin/env python3
"""models.py — A FRONTIER-MODEL DISPATCH NEEDS THE OWNER'S APPROVAL FOR THAT DISPATCH (DESIGN-pipeline.md 5.9; CLAUDE.md
Ownership: "A Mythos or Fable dispatch on either account needs the owner's explicit approval for that dispatch").

    python scripts/pipeline/models.py approve --job <id> --model <model> --owner-words "<the owner's words>" [--by <who>]
    python scripts/pipeline/models.py list                  # every approval, and whether a dispatch consumed it

THE TIER OF A DISPATCH (`tier`). An agent's command names its model by `--model`, else its role's definition does
(`--agent <role>`: the `model:` of `.claude/agents/<role>.md`, coord.agent_model, the one home the harness reads too).
A FRONTIER tier is a model of a family `model_rules.json` `routing.frontier` names (coord.frontier_models: `fable`,
`mythos`), matched in the model's name whatever its form (`fable`, `claude-fable-...`).

THE APPROVAL (`approve`). The record is `<coord>/model-approvals.jsonl` (`APPROVALS`), appended and never edited: an
APPROVAL {kind, job, model, owner_words, set_by, at} names the one job it approves and quotes the owner's words; it is
refused (ValueError, nothing written) without a job, without the owner's words, or for a model of no frontier family.
The owner's words are the owner's (CLAUDE.md Ownership): `approve` records them and decides nothing.

THE CHECK (`require`), at the start of every dispatch (the job step's `jobs.launch`, a first start and every resume): a
command whose tier is no frontier one needs nothing; a frontier one CONSUMES the oldest unconsumed approval naming that
job and that model's family, under the record's lock, by appending a CONSUMED {kind, job, model, approval_at, at}; with
none it raises `NotApproved` and the dispatch starts nothing. One approval is consumed by the one dispatch it names: a
resume of the same job is a second dispatch and needs a second approval.
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import json
import pathlib
import sys
from collections.abc import Sequence

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
for _p in (REPO / "scripts", REPO / "scripts" / "orchestrator"):
    if str(_p) not in sys.path:
        sys.path.append(str(_p))

import coord  # noqa: E402  (scripts/orchestrator/: the frontier families, a role's model, the coordination lock)
from standard_streams import ensure_utf8  # noqa: E402

APPROVALS = "model-approvals.jsonl"
APPROVAL, CONSUMED = "approval", "consumed"
LOCK = "model-approvals.lock"


class NotApproved(PermissionError):
    """A frontier-model dispatch with no unconsumed approval naming its job."""


def tier(argv: Sequence[str]) -> str:
    """The model the agent command `argv` runs on (module doc): its `--model`, else its `--agent` role's definition's;
    "" when it names neither."""
    args = list(argv)
    if "--model" in args[:-1]:
        return args[args.index("--model") + 1]
    if "--agent" in args[:-1]:
        return coord.agent_model(args[args.index("--agent") + 1])
    return ""


def frontier(model: str) -> str | None:
    """The frontier family `model` belongs to, or None (module doc)."""
    name = model.lower()
    return next((f for f in sorted(coord.frontier_models()) if f in name), None)


def _path(cdir: pathlib.Path) -> pathlib.Path:
    return cdir / APPROVALS


def entries(cdir: pathlib.Path) -> list[dict]:
    """Every line of the record, oldest first."""
    try:
        text = _path(cdir).read_text(encoding="utf-8")
    except FileNotFoundError:
        return []
    return [json.loads(x) for x in text.splitlines() if x.strip()]


def _append(cdir: pathlib.Path, entry: dict) -> None:
    from detached import open_shared_text  # noqa: PLC0415  (scripts/: THE one opener of a shared file)
    cdir.mkdir(parents=True, exist_ok=True)
    with open_shared_text(_path(cdir)) as fh:
        fh.write(json.dumps(entry, sort_keys=True, ensure_ascii=False) + "\n")


def _now(now: dt.datetime | None) -> str:
    return (now or dt.datetime.now(dt.timezone.utc)).isoformat(timespec="seconds")


def approve(cdir: pathlib.Path, job: str, model: str, owner_words: str, set_by: str,
            now: dt.datetime | None = None) -> dict:
    """Record the owner's approval of the one dispatch `job` on `model` (module doc, THE APPROVAL)."""
    if not job.strip():
        raise ValueError("an approval names the one job it approves (--job)")
    if not owner_words.strip():
        raise ValueError("an approval quotes the owner's words (--owner-words)")
    if frontier(model) is None:
        raise ValueError(f"{model!r} is of no frontier family ({', '.join(sorted(coord.frontier_models()))}): "
                         "it needs no approval")
    entry = {"kind": APPROVAL, "job": job.strip(), "model": model, "owner_words": owner_words.strip(),
             "set_by": set_by, "at": _now(now)}
    _append(cdir, entry)
    return entry


@dataclasses.dataclass(frozen=True)
class Standing:
    """One approval and the consumption that used it, if any."""
    approval: dict
    consumed: dict | None


def standing(cdir: pathlib.Path) -> list[Standing]:
    """Every approval with its consumption: a CONSUMED names its approval by job and `approval_at`."""
    rows = entries(cdir)
    used = {(e["job"], e["approval_at"]): e for e in rows if e.get("kind") == CONSUMED}
    return [Standing(e, used.get((e["job"], e["at"]))) for e in rows if e.get("kind") == APPROVAL]


def require(cdir: pathlib.Path, job: str, argv: Sequence[str], now: dt.datetime | None = None) -> dict | None:
    """THE CHECK (module doc): None for a command of no frontier tier; the approval it consumed for a frontier one;
    `NotApproved` when no unconsumed approval names `job` and that family."""
    model = tier(argv)
    family = frontier(model)
    if family is None:
        return None
    cdir.mkdir(parents=True, exist_ok=True)   # the lock's directory: a coordination directory with no record yet
    with coord.locked(cdir, LOCK):
        for s in standing(cdir):
            a = s.approval
            if s.consumed is None and a["job"] == job and frontier(str(a["model"])) == family:
                _append(cdir, {"kind": CONSUMED, "job": job, "model": model, "approval_at": a["at"], "at": _now(now)})
                return a
    raise NotApproved(f"job {job} runs on {model} ({family}), and no unconsumed approval of the owner's names this job "
                      f"in {_path(cdir)}: a {family} dispatch needs the owner's approval for that dispatch "
                      f"(python scripts/pipeline/models.py approve --job {job} --model {model} --owner-words \"...\")")


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    sub = ap.add_subparsers(dest="verb", required=True)
    p = sub.add_parser("approve", help="record the owner's approval of one dispatch")
    p.add_argument("--job", required=True)
    p.add_argument("--model", required=True)
    p.add_argument("--owner-words", required=True)
    p.add_argument("--by", default="operator", help="who records the owner's words")
    sub.add_parser("list", help="every approval and whether a dispatch consumed it")
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    if a.verb == "approve":
        try:
            e = approve(cdir, a.job, a.model, a.owner_words, a.by)
        except ValueError as exc:
            print(f"⛔ {exc}")
            return 2
        print(f"APPROVED {e['job']} on {e['model']}: \"{e['owner_words']}\"")
        return 0
    for s in standing(cdir):
        a_ = s.approval
        print(f"{a_['at']} {a_['job']} {a_['model']}: "
              + (f"consumed {s.consumed['at']}" if s.consumed else "unconsumed") + f" — \"{a_['owner_words']}\"")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
