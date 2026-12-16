#!/usr/bin/env python3
"""session_probe.py — the live state a session reads before touching code (the `session-start` skill runs it).

Prints the checkout's branch and cleanliness, the mailbox, the next free diagnostic code, the conformance-suite and
inventory counts, the work register's ranked list, and the verdicts of CI on main, the nightly and main's merge-queue
ruleset. Read-only, apart from re-rendering the two derived conformance views; safe to run any time.

Each section is one function that returns its lines; `run()` starts every section at once and prints the lines in
SECTIONS' order, so the wall time is the slowest section. A section that raises or runs past SECTION_TIMEOUT_S prints one
UNREAD line of its own and never costs the others theirs. Adding a section is one entry in SECTIONS.

Each rule the probe states stays beside the line that applies it: the rule itself lives in the script the section calls
(work.py, prune_worktrees.py, ...) and the probe prints, never recomputes.
"""
from __future__ import annotations

import datetime as dt
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import time
from concurrent.futures import Future, ThreadPoolExecutor
from typing import Callable

sys.path.append(str(pathlib.Path(__file__).resolve().parent))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

REPO = pathlib.Path(__file__).resolve().parents[1]

#: One command's hang guard. The slowest honest section is about ten seconds; the sections run side by side, so a hung one
#: costs this much once and the rest still print.
SECTION_TIMEOUT_S = 120


class Cmd:
    """One finished command: its exit code and its output, stdout then stderr as `2>&1` printed them, as lines."""

    def __init__(self, rc: int, out: str):
        self.rc, self.out = rc, out

    @property
    def lines(self) -> list[str]:
        return self.out.splitlines()

    @property
    def text(self) -> str:
        return " ".join(self.lines)


def run_cmd(argv: list[str]) -> Cmd:
    """`argv` in the repository root, output merged (`2>&1`) and read as UTF-8; a missing executable, a timeout or any
    other failure to RUN is raised (the section's own UNREAD line), never read as an empty answer."""
    env = {**os.environ, "PYTHONIOENCODING": "utf-8"}
    p = subprocess.run(argv, cwd=str(REPO), stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                       encoding="utf-8", errors="replace", timeout=SECTION_TIMEOUT_S, env=env)
    return Cmd(p.returncode, p.stdout or "")


def py(*args: str) -> Cmd:
    return run_cmd([sys.executable, *args])


def git(*args: str) -> Cmd:
    return run_cmd(["git", *args])


def gh(*args: str) -> Cmd:
    return run_cmd([shutil.which("gh") or "gh", *args])


def have_gh() -> bool:
    return shutil.which("gh") is not None


Section = Callable[[], list[str]]


# ── the nightly, first ──
def nightly() -> list[str]:
    """The nightly (.github/workflows/nightly.yml) runs the slow work no landing waits for — the NIST corpus through the
    CLI, the GnuCOBOL differential, the 1985 suite — and blocks nothing, so its red is read here or nowhere.
    Its record is the workflow's own run history; this prints the latest scheduled run's verdict, naming each red job."""
    unread = "nightly: gh unavailable — the nightly verdict is UNREAD (do not infer green)"
    if not have_gh():
        return [unread]
    try:
        listing = gh("run", "list", "--workflow", "nightly.yml", "--event", "schedule", "--limit", "1", "--json",
                     "databaseId,conclusion,status,createdAt")
        runs = json.loads(listing.out) if listing.rc == 0 and listing.out.strip() else []
        if not runs:
            return ["nightly: no scheduled run found — the nightly verdict is UNREAD (do not infer green)"]
        r = runs[0]
        when = gh_time(r.get("createdAt"))
        if r.get("status") != "completed":
            return [f"nightly: the run of {when} is {r.get('status')} — no verdict yet"]
        if r.get("conclusion") == "success":
            return [f"nightly: the run of {when} = success"]
        red = gh("run", "view", str(r["databaseId"]), "--json", "jobs", "--jq",
                 '[.jobs[] | select(.conclusion != "success" and .conclusion != "skipped") | .name] | join(", ")')
        names = red.out.strip() if red.rc == 0 else ""
        return [f"nightly: ⛔ the run of {when} = {r.get('conclusion')} — red: {names} "
                f"(gh run view {r['databaseId']} --log-failed)"]
    except Exception:  # noqa: BLE001 - a probe never breaks the session
        return [unread]


def gh_time(stamp: str | None) -> str:
    """A GitHub timestamp as the probe has always shown it (`MM/dd/yyyy HH:mm:ss`, the UTC clock)."""
    try:
        return dt.datetime.strptime(stamp or "", "%Y-%m-%dT%H:%M:%SZ").strftime("%m/%d/%Y %H:%M:%S")
    except ValueError:
        return str(stamp)


# ── branch, HEAD and cleanliness, the mailbox and the memory index ──
def tree_state() -> list[str]:
    branch = git("rev-parse", "--abbrev-ref", "HEAD").text
    head = git("rev-parse", "--short", "HEAD").text
    dirty = git("--no-optional-locks", "status", "--porcelain").lines
    out = [f"branch : {branch} @ {head}"]
    out.append(f"⚠ DIRTY TREE ({len(dirty)} paths) — commit or explain before proceeding" if dirty else "tree   : clean")
    unpushed = git("log", "--oneline", "@{u}..HEAD")
    pushed = unpushed.rc == 0 and unpushed.out.strip()
    out.append(f"⚠ UNPUSHED commits: {len(unpushed.lines)}" if pushed else "push   : up to date")
    return out


def restarts() -> list[str]:
    """Each host restart of the last three days, its cause, and the sessions it killed that nobody resumed: a restart ends
    every agent at once and leaves no report, so the first session after it must read it here. The rule
    and the ⛔ live in host_restarts.py."""
    return py("scripts/host_restarts.py").lines


def mailbox() -> list[str]:
    """The two attended sessions' mailbox: this session's open messages and whether it has an inbox watcher armed."""
    return py("scripts/orchestrator/mailbox.py", "status").lines


def memory_index() -> list[str]:
    """The auto-memory index rides EVERY turn of every session and agent (its size is a recurring
    cost). The cap and the key of its path live once, in account.py; the probe prints its line and flags it
    over the cap, so the drift is seen when it starts instead of measured once."""
    r = py("scripts/orchestrator/account.py", "--memory-index")
    return [f"{'⛔ ' if r.rc != 0 else ''}{r.text}"]


# ── the diagnostic band ──
DIAG_CODE = re.compile(r"\bCOBOL(\d{4})\b")
DIAG_CATALOG_CODE = re.compile(r'"COBOL(\d{4})"')
DIAG_CATALOG = "src/WiseOwl.Cobol.Editions/Diagnostics/DiagnosticCatalog.cs"


def diag() -> list[str]:
    """The next free diagnostic code: one above the CEILING of every COBOL#### code in src/**/*.cs (outside bin/obj) and
    every quoted code in the catalog. Both scans count: the compiler's raw codes are not all catalog descriptors, and a
    catalog code above every emitted one is an orphan descriptor (the COBOL1573/1518 collision)."""
    src_max = 0
    for p in (REPO / "src").rglob("*.cs"):
        if {"bin", "obj"} & set(p.relative_to(REPO).parts):
            continue
        text = p.read_text(encoding="utf-8", errors="replace")
        src_max = max([src_max, *(int(m.group(1)) for m in DIAG_CODE.finditer(text))])
    cat = (REPO / DIAG_CATALOG).read_text(encoding="utf-8", errors="replace")
    cat_max = max((int(m.group(1)) for m in DIAG_CATALOG_CODE.finditer(cat)), default=0)
    return [f"diag   : src max COBOL{src_max:04d} · catalog max COBOL{cat_max:04d} → next free = "
            f"COBOL{max(src_max, cat_max) + 1:04d}"]


# ── the VCR todo count ──
def vcr() -> list[str]:
    text = (REPO / "docs" / "VERSION_CHANGE_REFERENCE.md").read_text(encoding="utf-8", errors="replace")
    return [f"VCR    : {text.count('<!-- todo -->')} todo anchors remaining (P14 Step 1 drives to zero)"]


# ── conformance suite counts: the tests of the clause folders and WiseOwl's refusals ──
def suite() -> list[str]:
    tests = 0
    for cases in ("conformance-suite/cases", "conformance-suite/wiseowl/cases"):
        with os.scandir(REPO / cases) as clauses:
            for clause in clauses:
                if clause.is_dir():
                    with os.scandir(clause.path) as files:
                        tests += sum(1 for f in files if f.is_file() and f.name.lower().endswith(".cob"))
    with os.scandir(REPO / "conformance-suite" / "wiseowl" / "diagnostics") as files:
        refusals = sum(1 for f in files if f.is_file() and f.name.lower().endswith(".json"))
    return [f"suite  : {tests} tests · {refusals} WiseOwl refusals (conformance-suite/)"]


# ── the traceability inventory ──
def inventory() -> list[str]:
    """Each edition's inventory is a VIEW, its catalog joined with its store and each rule's state computed (by
    scripts/spec/inventory_view.py): the probe prints the view's own summary, each edition's rules and GAP count
    side by side, then each edition's verdicts and its CONFORMS rows still a spec-derived test from closing."""
    return py("scripts/spec/inventory_view.py", "--summary").lines


def work_next() -> list[str]:
    """The work register's ranked list (kb/Work/, ranked on what a defect does to a user's program)."""
    if not (REPO / "kb" / "Work").is_dir():
        return []
    return py("scripts/spec/work.py", "next").lines


def work_check() -> list[str]:
    """`work.py check` only to learn whether the register has malformed items (`next` stops on an unreadable note, but a
    note that parses and breaks a rule only `check` finds). It runs beside `next`, not after it."""
    if not (REPO / "kb" / "Work").is_dir():
        return []
    if py("scripts/spec/work.py", "check").rc != 0:
        return ["work   : the kb/Work register has malformed items - run: python scripts/spec/work.py check"]
    return []


def rendered_views() -> list[str]:
    """⛔ THE VAULT'S BURN-DOWN IS A RENDERED VIEW (kb/Work PB3026; scripts/rendered_views.py): kb/Conformance/ is gitignored
    and was once STALE for days because it was a file someone had to remember to regenerate (five of twelve clause notes
    wrong, §15 claiming 533 GAP where the live number was 481). A copy cannot be stale if it is RENDERED here, from the
    inventory read above, at every session start; the render is cheap and the directory is gitignored, so the checkout
    stays clean. The conformance statement is a rendered view too: docs/CONFORMANCE.md from
    docs/conformance/. A render refuses to overwrite a hand-edited copy (rendered_views rule (e)), so a failure here names
    an edit to carry. The two renders run one after the other: they share the inventory's caches."""
    out = []
    if py("scripts/rendered_views.py", "conformance-burn-down").rc != 0:
        out.append("vault  : the kb/Conformance burn-down did not render - run: python scripts/rendered_views.py "
                   "conformance-burn-down")
    if py("scripts/rendered_views.py", "conformance").rc != 0:
        out.append("conform: docs/CONFORMANCE.md did not render - run: python scripts/rendered_views.py conformance")
    return out


def ci_disabled() -> list[str]:
    """⛔ A DISABLED GATE MUST NOT BE INVISIBLE. Reported here because the probe is the one thing every session reads, and
    "CI is off" is exactly the kind of live state that rots into a false sense of coverage (feedback_green_gates_arent_
    evidence) — the battery is NOT a superset of CI: it is Windows/DEBUG only, so the Linux legs and the Release
    configuration are verified by CI and by nothing else. A disabled workflow, as during
    an Actions outage, queues nothing on a push. It prints ONLY while some workflow is non-active, so it clears
    itself the moment CI comes back. Re-enabling is an OWNER decision; the re-entry sequence is in plan §0. Network-
    tolerant: any failure to reach GitHub is silent, so the probe still works offline. The repository is read from the
    remote, never hard-coded (kb/Work PB3078)."""
    try:
        repo = gh("repo", "view", "--json", "nameWithOwner", "--jq", ".nameWithOwner")
        if repo.rc != 0 or not repo.text:
            return []
        wf = gh("api", f"repos/{repo.text}/actions/workflows", "--jq",
                '.workflows[] | select(.state != "active") | "\\(.name) [\\(.state)]"')
        if wf.rc == 0 and wf.text:
            return [f"ci     : ⛔ DISABLED — {wf.text}  (re-enable: gh workflow enable 'Build and Test')",
                    "         every gate is LOCAL until then: pwsh scripts/build-local.ps1"]
    except Exception:  # noqa: BLE001
        pass
    return []


def ci_main() -> list[str]:
    """⛔ AND IS THE ENABLED WORKFLOW ACTUALLY PASSING? The check above answers "is CI running at all" and says nothing about
    the VERDICT, so a red main is invisible to a session that reads only this probe: main can stay red across many
    consecutive completed runs while every landing reports green, because no step
    of the landing protocol looks at CI after the push and the battery cannot see the Linux legs. Printed
    unconditionally — a green line is the positive evidence a silence never is. Degrades to one quiet line with no gh, no
    network and no runs."""
    unread = "ci     : gh unavailable — CI verdict UNREAD (do not infer green)"
    if not have_gh():
        return [unread]
    try:
        r = gh("run", "list", "--branch", "main", "--limit", "1", "--json", "conclusion,headSha,status,displayTitle")
        runs = json.loads(r.out) if r.rc == 0 and r.out.strip() else []
        if not runs:
            return ["ci     : no runs found on main"]
        run, sha = runs[0], str(runs[0]["headSha"])[:8]
        if run.get("status") != "completed":
            return [f"ci     : last run on main @ {sha} is {run.get('status')} — no verdict yet"]
        if run.get("conclusion") == "success":
            return [f"ci     : last run on main @ {sha} = success"]
        return [f"ci     : ⛔ last run on main @ {sha} = {run.get('conclusion')} — its failed logs: "
                "gh run view --branch main --log-failed"]
    except Exception:  # noqa: BLE001
        return [unread]


def merge_queue() -> list[str]:
    """Whether main's ruleset (the merge queue that a pull request set to auto-merge joins) matches the committed
    scripts/orchestrator/ruleset-main.json. The rule lives on the server, outside this repository, so nothing else in
    the tree notices it changing. `ruleset.py check` exits 0 ACTIVE, 1 DRIFT, 3 ABSENT, 4 UNREAD."""
    q = py("scripts/orchestrator/ruleset.py", "check")
    line = q.lines[0] if q.lines else f"ruleset.py check printed nothing (exit {q.rc})"
    if q.rc == 0:
        return [f"queue  : {line} — land with: gh pr create, then gh pr merge <n> --auto"]
    if q.rc == 4:
        return [f"queue  : merge queue state UNREAD ({line})"]
    return [f"queue  : ⛔ {line} (python scripts/orchestrator/ruleset.py check)"]


# THE ORDER THE LINES PRINT IN is this list's, the order the sequential probe printed them; the sections run at once.
# (name for the UNREAD line, section). The inventory block is one group: its four reads start together.
SECTIONS: list[tuple[str, Section]] = [
    ("nightly", nightly),
    ("tree", tree_state),
    ("restarts", restarts),
    ("mailbox", mailbox),
    ("memory index", memory_index),
    ("diag", diag),
    ("VCR", vcr),
    ("suite", suite),
    ("inventory", inventory),
    ("work next", work_next),
    ("work check", work_check),
    ("rendered views", rendered_views),
    ("ci disabled", ci_disabled),
    ("ci main", ci_main),
    ("merge queue", merge_queue),
]
PROBE_BANNER = "=== the worklist is kb/Work (work.py next, above); plan §0 is live state ==="


def guarded(name: str, section: Section) -> list[str]:
    try:
        return section()
    except Exception as exc:  # noqa: BLE001 - a probe never breaks the session; the section says it could not read
        return [f"{name:7}: UNREAD ({type(exc).__name__}: {str(exc)[:200]}) — do not infer it is fine"]


def run(pool: ThreadPoolExecutor | None = None, sections: list[tuple[str, Section]] | None = None) -> str:
    """The probe's whole text. `pool`: the caller's, else one sized for the sections; `sections`: a self-test's own."""
    sections = SECTIONS if sections is None else sections
    own = pool is None
    pool = pool or ThreadPoolExecutor(max_workers=len(sections))
    try:
        started = time.strftime("%Y-%m-%d %H:%M")
        futures: list[Future[list[str]]] = [pool.submit(guarded, n, s) for n, s in sections]
        out = [f"=== SESSION PROBE ({started}) ==="]
        for f in futures:
            out += f.result()
        out.append(PROBE_BANNER)
        return "\n".join(out)
    finally:
        if own:
            pool.shutdown()


if __name__ == "__main__":
    ensure_utf8()
    print(run())
