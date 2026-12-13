#!/usr/bin/env python3
"""SessionStart hook — inject the mechanical live-state probe into the session.

Plan §0's bootstrap step ③ is "run session_probe.py". As a manual ritual it gets skipped; as a hook it cannot be.
Never fails the session: any error is reported as context, not raised.

In a claude.ai cloud session (CLAUDE_CODE_REMOTE=true) it first does the per-CLONE setup: the PUBLIC
`tools/claude-skills` submodule (the fleet scripts and the brent-tools base skills — cloud sessions do not receive the
project's plugin marketplace, so the overlays read the base SKILL.md files from it), then the private
`specs-private` submodule (a fresh clone has no submodules; it holds the licensed PDF that `render-spec-page.py` and
the figure audits read — `cite.py` and `specs/ISO_COBOL_2023.md` live in the main repo and need no submodule — and it
clones only when BrentRector/COBOL-private is attached to the session) and the git-ignored GnuCOBOL corpus. The VM toolchain, and the user-level
shim that makes this hook fire when the session starts in /home/user rather than the repo, come from
scripts/cloud/setup-env.sh. Locally the hook stays read-only: a missing `tools/claude-skills` is reported with the
command that fetches it.
"""
import json
import os
import pathlib
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams and session_probe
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


def probe(pool: ThreadPoolExecutor) -> str:
    """The live-state probe (scripts/session_probe.py), its sections concurrent on `pool`. Each section
    guards itself, so only a failure of the driver as a whole reaches here."""
    try:
        import session_probe
        return session_probe.run(pool).strip() or "session-probe produced no output"
    except Exception as exc:  # noqa: BLE001 - a hook must never break the session
        return f"session-probe failed: {exc}"


def hook_payload() -> dict:
    """The SessionStart payload on stdin (session_id, transcript_path, source, …); {} when there is none (a hand run)."""
    try:
        if sys.stdin is None or sys.stdin.isatty():
            return {}
        data = json.loads(sys.stdin.read() or "{}")
        return data if isinstance(data, dict) else {}
    except (OSError, ValueError):
        return {}


def tooling(payload: dict) -> str:
    # R49: every adopted capability is checked at session start; what needs the owner becomes a question, not a skip.
    # The payload carries what only the session knows, e.g. its permission mode.
    try:
        sys.dont_write_bytecode = True   # no __pycache__ litter in the tree on every session start
        sys.path.insert(0, str(pathlib.Path(__file__).parent))
        import tooling_check
        return "\n\n" + tooling_check.check(payload)
    except Exception as exc:  # noqa: BLE001 - a hook must never break the session
        return f"\n\nTOOLING check failed: {exc} — ASK-OWNER: run python scripts/hooks/tooling_check.py and report"


def session_lane() -> str:
    """'operator' | 'mythos' (the two attended lanes, by mailbox.py's ONE lane rule), 'loop:<unit type>' for a loop unit
    (the supervisor exports COBOL_LOOP_UNIT), 'solo' where no coordination directory exists (a cloud session, a clone
    elsewhere), 'unknown' when the rule cannot be read — never an exception (a hook must never break the session)."""
    try:
        sys.path.insert(0, str(REPO / "scripts" / "orchestrator"))
        import coord
        import mailbox
        if os.environ.get(coord.LOOP_UNIT_ENV):
            return f"loop:{os.environ[coord.LOOP_UNIT_ENV]}"
        cdir = coord.coord_path(None)
        return mailbox.lane(cdir) or "unknown" if cdir.is_dir() else "solo"
    except Exception:  # noqa: BLE001
        return "unknown"


# Owner: "Be sure to setup all session start and resume processes to always use these skills, as
# appropriate". A resumed attended session (`claude --resume <id>`) gets no restart prompt, only this hook, so the hook
# is the one place that names the skills for every start, resume, clear and compaction, in every lane.
WORK_SKILLS = ("Then, as the work arises: `spec-lookup` before any COBOL semantics, syntax or output question · "
               "`land-a-fix` for a spec-derived fix · `gate` before every commit or merge · `kb-sync` after a landing · "
               "`review` for a review · `architecture-review` for R2/R3 work · `new-construct` for a construct, grammar "
               "rule or reserved word. A project skill that names a base (`brent-tools:…`) loads that base first.")
LANE_SKILLS = {
    "operator": "Lane OPERATOR (the config dir operator-session.json names): `workstream` holds the loop's procedures "
                "(supervising, steering, landing); act on the probe's `mailbox` line (arm this session's inbox watcher).",
    "mythos": "Lane MYTHOS: the codebase is this session's to decide (CLAUDE.md, Ownership; kb/Work PB5112), a Fable or "
              "Mythos spend beyond what the owner approved stays the owner's; `workstream` is a tool when you run a "
              "fleet; act on the probe's `mailbox` line (arm this session's inbox watcher).",
    "solo": "No two-lane coordination directory here: `workstream` is a tool when you run a fleet.",
    "unknown": "Lane unknown (the lane rule could not be read): check `python scripts/orchestrator/mailbox.py status`.",
}


#: The loop's agent sessions that are not units: the job runner (jobs.run_job) marks the agent of every job a lane or a
#: unit starts with jobs.LANE_UNIT.
LANE_AGENT_UNITS = ("review-lane",)


def skills_block(source: str, lane: str) -> str:
    """The SKILLS block that heads the hook's context: what to load now, by how the session started and its lane."""
    head = "SKILLS (owner 2026-10-08: every session start and resume loads them)."
    if lane.startswith("loop:"):
        unit = lane.split(":", 1)[1]
        if unit in LANE_AGENT_UNITS:
            return (f"{head} Loop lane agent `{unit}`: your prompt and your role's definition are your whole task; invoke "
                    "no skill (kb/Work PB3780: no dispatched agent loads one). Arm no inbox watcher.\n\n")
        return (f"{head} Loop unit `{unit}`: 1. invoke `session-start` first (your unit prompt says the same); 2. the "
                f"skills your unit prompt names (`workstream` for land and wave units). Arm no inbox watcher.\n\n")
    lane_line = LANE_SKILLS.get(lane, LANE_SKILLS["unknown"])
    if source == "compact":
        return (f"{head} Context was COMPACTED: the skills invoked before it stay in force (the harness lists them); "
                f"re-invoke one before applying it if its text is no longer in your context. {lane_line}\n\n")
    return f"{head}\n1. Invoke `session-start` NOW, before any other step.\n2. {lane_line}\n3. {WORK_SKILLS}\n\n"


#: The lanes whose session ensures the landing driver: the two of the coordination directory (DESIGN-landing-pipeline.md
#: section 9.4: the one driver serves every account lane and needs no supervisor).
DRIVER_LANES = ("operator", "mythos")


def ensure_driver(lane: str, run=subprocess.run) -> str:
    """The MAIN checkout's `landing_driver.py ensure` for an attended session of a coordinated lane (a session in a
    worktree runs main's, never its branch's): it starts the driver when none runs and returns at once. Never fails the
    session: an error is a line."""
    if lane not in DRIVER_LANES or os.environ.get("CLAUDE_CODE_REMOTE") == "true":
        return ""
    try:
        sys.path.insert(0, str(REPO / "scripts" / "orchestrator"))
        import account  # noqa: PLC0415  (account.main_checkout: THE main working tree of a checkout)
        main = account.main_checkout(REPO)
        r = run([sys.executable, str(main / "scripts" / "orchestrator" / "landing_driver.py"), "ensure"],
                capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=60, cwd=str(main))
        said = " ".join((r.stdout or r.stderr or "").split())
        return f"landing driver: {said or f'ensure exit {r.returncode}'}\n\n"
    except Exception as exc:  # noqa: BLE001 - a hook must never break the session
        return f"landing driver: not ensured ({type(exc).__name__}: {exc})\n\n"


def _self_test() -> int:
    fails: list[str] = []

    def check(what: str, ok: bool) -> None:
        if not ok:
            fails.append(what)

    op = skills_block("resume", "operator")
    check("a resumed operator invokes session-start first", "1. Invoke `session-start` NOW" in op)
    check("the operator lane loads workstream and arms its watcher", "`workstream`" in op and "watcher" in op)
    check("the work skills are named", all(s in op for s in ("`gate`", "`spec-lookup`", "`land-a-fix`", "`kb-sync`")))
    check("a startup and a clear read the same as a resume",
          skills_block("startup", "operator") == op == skills_block("clear", "operator"))
    my = skills_block("startup", "mythos")
    check("the Mythos lane names what stays the owner's and its watcher", "stays the owner" in my and "watcher" in my)
    cp = skills_block("compact", "operator")
    check("a compaction keeps the loaded skills instead of restarting", "stay in force" in cp and "NOW" not in cp)
    wave = skills_block("startup", "loop:wave")
    check("a wave unit loads session-start then workstream, and arms no watcher",
          "`session-start` first" in wave and "`workstream`" in wave and "Arm no inbox watcher" in wave)
    sys.path.insert(0, str(REPO / "scripts" / "orchestrator"))
    import jobs
    agent = skills_block("startup", f"loop:{jobs.LANE_UNIT}")
    check("a job's agent (the unit type the job runner exports) loads no skill and arms no watcher (kb/Work PB4070)",
          jobs.LANE_UNIT in LANE_AGENT_UNITS and "invoke no skill" in agent and "Arm no inbox watcher" in agent
          and "`session-start` first" not in agent)
    check("a solo session has no mailbox to watch", "watcher" not in skills_block("startup", "solo"))
    check("an unreadable lane falls back without a watcher claim", "mailbox.py status" in skills_block("resume", "bogus"))
    check("session_lane never raises", isinstance(session_lane(), str))
    seen: list[list[str]] = []

    class Done:
        returncode, stdout, stderr = 0, "driver: started (pid 7, log)", ""
    said = ensure_driver("operator", run=lambda argv, **kw: seen.append(argv) or Done())
    check("an attended operator session ensures the landing driver and says what `ensure` said (section 9.4)",
          len(seen) == 1 and seen[0][-1] == "ensure" and "started (pid 7" in said)
    import account
    check("the `ensure` a session runs is the main checkout's, also from a worktree (section 9.4)",
          len(seen) == 1 and pathlib.Path(seen[0][1]) == account.main_checkout(REPO) / "scripts" / "orchestrator" /
          "landing_driver.py")
    check("a loop agent or a solo session ensures no driver",
          ensure_driver("loop:review-lane", run=lambda argv, **kw: seen.append(argv)) == ""
          and ensure_driver("solo", run=lambda argv, **kw: seen.append(argv)) == "" and len(seen) == 1)

    def boom(argv, **kw):
        raise OSError("no python")
    check("a driver that cannot be ensured is a line, never a failed session",
          "not ensured (OSError" in ensure_driver("mythos", run=boom))
    for f in fails:
        print("FAIL:", f)
    print(f"=== SESSION-START HOOK SELF-TEST: {'GREEN' if not fails else f'RED ({len(fails)})'} ===")
    return 1 if fails else 0


def main() -> None:
    payload = hook_payload()   # read FIRST, before any read of the repository starts
    import session_probe
    # The probe's sections and the tooling check are independent reads: all start at once, the text keeps its order, and
    # the hook takes as long as the slowest read, not the sum (32.7 s typical, 107 s worst measured).
    with ThreadPoolExecutor(max_workers=len(session_probe.SECTIONS) + 2) as pool:
        tooling_text = pool.submit(tooling, payload)
        lane = session_lane()
        driver = pool.submit(ensure_driver, lane)
        probe_text = probe(pool)
        text = skills_block(str(payload.get("source") or "startup"), lane) + init_cloud_submodules() + \
            local_skills_hint() + (
                "Mechanical live state (scripts/session_probe.py). Plan §0 is the live-state SSOT; "
                "this is the computed half.\n\n" + probe_text
            ) + tooling_text.result() + driver.result()
    json.dump(
        {"hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": text}},
        sys.stdout,
    )


if __name__ == "__main__":
    ensure_utf8()
    if sys.argv[1:] == ["--self-test"]:
        sys.exit(_self_test())
    main()
