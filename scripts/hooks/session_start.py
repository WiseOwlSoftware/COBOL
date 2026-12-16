#!/usr/bin/env python3
"""SessionStart hook — one short line of context, plus the per-clone setup a cloud session needs.

It points the session at the `session-start` skill (which runs scripts/session_probe.py and reads the work register),
and runs the tooling check (scripts/hooks/tooling_check.py: it repairs what needs no permission, such as git's
`core.hooksPath` for the pre-push licence-stamp scan and the telemetry sink budget.py reads) and prints only its lines
that need attention. A missing public `tools/claude-skills` submodule is named.

In a claude.ai cloud session (CLAUDE_CODE_REMOTE=true) it first does the per-CLONE setup: the PUBLIC
`tools/claude-skills` submodule (the brent-tools base skills — cloud sessions do not receive the project's plugin
marketplace), then the private `specs-private` submodule (the licensed PDF that `render-spec-page.py` and the figure
audits read; it clones only when BrentRector/COBOL-private is attached to the session) and the git-ignored GnuCOBOL
corpus. The VM toolchain, and the user-level shim that makes this hook fire when the session starts in /home/user
rather than the repo, come from scripts/cloud/setup-env.sh.
Never fails the session: any error is reported as context, not raised.
"""
import json
import os
import pathlib
import subprocess
import sys
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
sys.dont_write_bytecode = True   # no __pycache__ litter in the tree on every session start
from standard_streams import ensure_utf8  # noqa: E402

REPO = pathlib.Path(__file__).resolve().parents[2]


SKILLS = "tools/claude-skills"   # the PUBLIC brent-tools plugin: fleet scripts + base skills


def skills_missing() -> bool:
    return not (REPO / SKILLS / ".claude-plugin" / "plugin.json").exists()


def init_cloud_submodules() -> str:
    if os.environ.get("CLAUDE_CODE_REMOTE") != "true":
        return ""
    out = ""
    # The public submodule FIRST and on its own: the fleet scripts (orient.py, fix_clusters.py, status_delta.py)
    # and the base skills live there, and a failure of the private one below must not cost them.
    for args, fix in (
            ([SKILLS], "attach BrentRector/claude-skills to this session if the proxy refuses the public repository"),
            (["--depth", "1", "--recursive"], "the cloud GitHub proxy only serves repositories attached to the "
                                              "session — attach BrentRector/COBOL-private to this session (or the "
                                              "routine's sources)")):
        cmd = ["git", "submodule", "update", "--init", *args]
        try:
            r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace",
                               timeout=180, cwd=str(REPO))
            status = "ok" if r.returncode == 0 else (
                f"FAILED (exit {r.returncode}): {(r.stderr or r.stdout).strip()}\nFIX: {fix}, then re-run "
                f"`{' '.join(cmd)}`.")
        except Exception as exc:  # noqa: BLE001 - a hook must never break the session
            status = f"FAILED: {exc}"
        out += f"cloud session: {' '.join(cmd[1:])} → {status}\n"
    return out + fetch_cloud_corpus() + "\n"


def local_skills_hint() -> str:
    """Locally the hook stays read-only: a missing public submodule is reported, never fetched."""
    if os.environ.get("CLAUDE_CODE_REMOTE") == "true" or not skills_missing():
        return ""
    return (f"⚠ {SKILLS} is not checked out: the fleet scripts and the brent-tools base skills live there. "
            f"RUN: git submodule update --init {SKILLS}\n\n")


def fetch_cloud_corpus() -> str:
    """The git-ignored GnuCOBOL corpus (tests/external/) is per CLONE, so a cloud session starts without it and the
    population gate (scripts/corpus_sweep.py --self-test) and the differential cannot measure it.
    setup-env.sh pre-caches the pinned tarball; copying it in first makes the fetch skip the download.
    The rule (fetch when absent, a failed fetch named) is scripts/external_corpus.py's, the one every gate applies.
   """
    import shutil
    sys.path.insert(0, str(REPO / "scripts"))
    import external_corpus
    cached = pathlib.Path("/opt/wiseowl-cobol-cache/gnucobol-3.2.tar.xz")
    target = REPO / "tests" / "external" / cached.name
    out: list[str] = []

    def captured(cmd: list[str], cwd: pathlib.Path) -> int:
        r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=180,
                           cwd=str(cwd))
        out.append((r.stdout or "") + (r.stderr or ""))
        return r.returncode

    try:
        if cached.exists() and not target.exists():
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(cached, target)
        if external_corpus.present(REPO):
            status = "present"
        elif not external_corpus.ensure(REPO, lambda _: None, captured):
            status = "ok"
        else:
            text = "".join(out)
            status = (f"{external_corpus.FETCH_FAILED}: "
                      + next((l for l in text.splitlines() if l.startswith("FETCH FAILED")), text.strip()[-400:]))
    except Exception as exc:  # noqa: BLE001 - a hook must never break the session
        status = f"FAILED: {exc}"
    return f"cloud session: GnuCOBOL corpus fetch → {status}\n"


def hook_payload() -> dict:
    """The SessionStart payload on stdin (session_id, transcript_path, source, …); {} when there is none (a hand run)."""
    try:
        if sys.stdin is None or sys.stdin.isatty():
            return {}
        data = json.loads(sys.stdin.read() or "{}")
        return data if isinstance(data, dict) else {}
    except (OSError, ValueError):
        return {}


#: The one line of context every start, resume and clear gets; a compaction keeps the skills already loaded.
START_LINE = ("Invoke the `session-start` skill first: it runs `python scripts/session_probe.py`, reads "
              "`python scripts/spec/work.py next` and the account's resume file.")
COMPACT_LINE = "Context was compacted: the skills loaded before it stay in force; re-invoke one if its text is gone."


def context(source: str) -> str:
    return COMPACT_LINE if source == "compact" else START_LINE


def _self_test() -> int:
    fails: list[str] = []

    def check(what: str, ok: bool) -> None:
        if not ok:
            fails.append(what)

    check("a start names the session-start skill", "`session-start`" in context("startup"))
    check("a start, a resume and a clear read the same", context("startup") == context("resume") == context("clear"))
    check("a compaction does not restart the session", "session-start" not in context("compact"))
    check("the line stays short", len(START_LINE) < 200)
    for f in fails:
        print("FAIL:", f)
    print(f"=== SESSION-START HOOK SELF-TEST: {'GREEN' if not fails else f'RED ({len(fails)})'} ===")
    return 1 if fails else 0


#: The tooling check's statuses that need no attention: they are not printed.
QUIET = ("OK", "N/A")


def tooling(payload: dict) -> str:
    """The tooling check's lines that need attention (REPAIRED, ASK-OWNER, UNREAD, ...), each on its own line; "" when
    every line is OK or N/A. Never fails the session."""
    try:
        sys.path.insert(0, str(pathlib.Path(__file__).parent))
        import tooling_check
        lines = tooling_check.check(payload).splitlines()
    except Exception as exc:  # noqa: BLE001 - a hook must never break the session
        return f"TOOLING check failed: {exc} — run python scripts/hooks/tooling_check.py\n"
    loud = [l for l in lines if l.startswith("  ") and l.split()[:1] and l.split()[0] not in QUIET]
    return "".join(f"TOOLING:{l}\n" for l in loud)


def main() -> None:
    payload = hook_payload()
    text = (init_cloud_submodules() + local_skills_hint() + tooling(payload)
            + context(str(payload.get("source") or "startup")))
    json.dump({"hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": text}}, sys.stdout)


if __name__ == "__main__":
    ensure_utf8()
    if sys.argv[1:] == ["--self-test"]:
        sys.exit(_self_test())
    main()
