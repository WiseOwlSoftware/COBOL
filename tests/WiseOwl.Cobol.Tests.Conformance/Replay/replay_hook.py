"""replay_hook.py - the hook of the REPLAY adapter (kb/Work PB6829; DESIGN-conformance-suite.md section 5).

The runner-drift test (tests/WiseOwl.Cobol.Tests.Conformance/ConformanceSuiteRunnerDriftTests.cs) holds run.py's verdicts equal to the
in-process runner's. run.py judges what its adapter's operations OBSERVE; this hook makes each operation answer with what the
in-process runner observed of the same test (the recording the test wrote: a compile's exit code and printed text, a program's standard
output and output file), so run.py's whole verdict logic runs over the in-process runner's observations and no compiler or program is
started a second time. A compile the in-process compiler threw on is recorded as the command reports one (Program.RunGuarded: exit 70
and its internal-error text), so run.py reads it as it reads the real command's.

A compile the in-process runner does not make as the command makes it (a recording row marked `command`: at 85 the command writes the
default source listing, which the in-process compile omits) is DECLINED (None): run.py's own compile command, through the adapter's
warm compile server, makes it, so the command's listing path is compiled, and judged by run.py, for every such test.

The replay adapter is the real WiseOwl adapter with this hook added and two variables, `recording` and `log`, set to the recording's and
the log's paths. run.py still fills every argv template, builds every environment and stages every file as it does for the real
adapter: the hook writes each such input into the LOG, which the test compares with what the in-process runner used (the options the
command's own parser reads from the argv, the environment, the standard input, the staged files). The environment is logged as what
run.py changed of the environment it inherited (every key it set, changed or removed), and the inherited environment once beside the log
(`<log>.inherited.json`), so the test compares whole environments with no list of variables.

Standard library only."""
from __future__ import annotations

import base64
import hashlib
import json
import os
import threading
from pathlib import Path

from config import Step

#: the environment run.py inherited, as this module (loaded with the adapter, before any operation) saw it.
_INHERITED = dict(os.environ)

_lock = threading.Lock()
_recordings: dict[str, dict[tuple[str, str], dict]] = {}


def _recording(path: str) -> dict[tuple[str, str], dict]:
    with _lock:
        if path not in _recordings:
            rows = json.loads(Path(path).read_text(encoding="utf-8"))
            _recordings[path] = {(r["id"], r["operation"]): r for r in rows}
        return _recordings[path]


def _files(work: Path) -> dict[str, str]:
    """Every file of the working directory, by path relative to it, with its SHA-256."""
    return {p.relative_to(work).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
            for p in sorted(work.rglob("*")) if p.is_file()}


def _changes(environment: dict[str, str]) -> dict[str, str | None]:
    """Every key whose value differs from the inherited environment's: its new value, or None where it was removed."""
    changed: dict[str, str | None] = {k: v for k, v in sorted(environment.items()) if _INHERITED.get(k) != v}
    changed.update({k: None for k in sorted(_INHERITED) if k not in environment})
    return changed


def _log(ctx, test_id: str) -> None:
    row = {"id": test_id, "operation": ctx.operation, "argv": list(ctx.argv or ()), "cwd": str(ctx.work),
           "environment": _changes(ctx.environment),
           "stdin": None if ctx.stdin is None else hashlib.sha256(ctx.stdin).hexdigest(),
           "files": _files(ctx.work) if ctx.operation != "run" else {}}
    inherited = Path(ctx.placeholders["log"] + ".inherited.json")
    with _lock:
        if not inherited.is_file():
            inherited.write_text(json.dumps(_INHERITED), encoding="utf-8")
        with open(ctx.placeholders["log"], "a", encoding="utf-8", newline="\n") as log:
            log.write(json.dumps(row) + "\n")


def _answer(ctx) -> Step | None:
    source = ctx.placeholders["source"]
    test_id = source[: source.rindex(".")]
    _log(ctx, test_id)
    seen = _recording(ctx.placeholders["recording"]).get((test_id, ctx.operation))
    if seen is None:
        # The in-process runner never made this operation, so run.py must not need its answer: a hang is no verdict, and the
        # test compares the verdicts, which names the test if the in-process runner went on to judge it.
        return Step(None, timed_out=True)
    if seen["outcome"] == "hung":
        return Step(None, timed_out=True)
    if seen.get("command"):
        return None   # declined: the adapter's own compile command makes it (run.py `operation`)
    output = seen.get("output-file")
    if output is not None:
        (ctx.work / output["name"]).write_bytes(base64.b64decode(output["content"]))
    return Step(seen["exit"], stdout=seen["stdout"].encode("utf-8"), stderr=seen["stderr"].encode("utf-8"))


def compile(ctx) -> Step | None:  # noqa: A001 - the hook interface's operation names (config.py)
    return _answer(ctx)


def flag(ctx) -> Step | None:
    return _answer(ctx)


def run(ctx) -> Step | None:
    return _answer(ctx)   # never declined: the recording marks only a compile `command`
