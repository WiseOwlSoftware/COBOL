#!/usr/bin/env python3
"""train.py — THE TRAIN: N file-disjoint READY branches merged into ONE train branch, gated ONCE, reviewed once, landed
once, with ONE DEVLOG entry (kb/Work PB6357 item 1, owner 2026-11-28: "bundle a dozen or so fixes into one
build/test/verify pass"; docs/rearchitecture/DESIGN-orchestrator-loop.md section 17).

    python scripts/orchestrator/train.py plan [--n N]                    # the READY branches, the train they make, who waits
    python scripts/orchestrator/train.py build [--n N] [--worktree DIR]  # the train branch + its report, from origin/main
    python scripts/orchestrator/train.py release <train id>              # the gate was GREEN at the train's tip: publish its DONE report
    python scripts/orchestrator/train.py bisect <train id> [--green|--red]   # the next subset to gate, or the red branch
    python scripts/orchestrator/train.py record <train id> --outcome green|red [--bisect-gates K] [--tokens T]
    python scripts/orchestrator/train.py waiting [--except BRANCH]       # the READY branches waiting for a train

WHY. An implementer's whole-population gate (~12 minutes, ~29.5 k Conformance and ~43 k Unit cases), its review, its
merge-queue run, its DEVLOG entry and its ledger publish are PER-LANDING costs that do not scale with the size of the fix
(PB6357: ~16 single-mechanism groups on 2026-11-27, each paying all of them). So an implementer runs only its targeted
tests and the cheap audits and reports `READY` (reports.Report.ready: its branch is complete, its goldens pass, the
whole population has NOT run). This script collects the READY branches into a train.

THE TRAIN. `plan` reads every fix-lane report; the newest of each branch that says READY, whose HEAD is the branch tip
(an agent resumed after its report describes no commit) and whose tip is not yet on main, is a READY branch. The train is
the first N of them (oldest report first) whose WORK files (everything but the register: `DEVLOG/` and `kb/Work/`, one
file per entry, which plain git merges) are pairwise DISJOINT; a branch that shares a file with one already chosen waits
for the next train, and so does one past N. N is `measured_params.train_n`: 20 to start, then moved by the measured trains
(landing_measure.py `train`).

THE BUILD. `build` makes the train branch `train-<id>` and its worktree from origin/main, merges each member with a merge
commit (never a rebase: the members' history stays), and a member whose merge conflicts is aborted and DROPPED to the
next train (the file-disjoint rule makes it rare: a conflict is a register file or a semantic overlap the files did not
show). It writes the train's report as `w<wave>t<k>-<lead>-report.md.pending` in coord.reports_dir() (no reader of
reports sees a `.pending` file: the DONE report the review and landing lanes act on must not exist before the gate
measured the train, kb/Work PB6357 review R1-2), naming every member. The operator gates the train's worktree ONCE; on
GREEN, `release <train id>` checks the gate record covers the train's tip (`enqueue.tested_locally`, the record the landing
reads) and renames the file to `...-report.md` with the evidence line, DONE: the existing review lane then reviews the ONE
train branch and the landing lane lands it through `enqueue.py land`. A RED train is never released (it is bisected);
a bisection's subset (`build --members`) is released only when its own gate is GREEN, so nothing reviews or lands a
subset beside the bisection. The members' `DEVLOG/pending-*.md` entries fold into the train's one entry at
the stamp (devlog.py stamp, kb/Work PB3693).

THE AUDITS FIRST (kb/Work PB6401; DESIGN-orchestrator-loop.md section 17.7). Before the report is written, `build` runs the
gate's audits alone on the merged train (`gate_audits`: the train tree's own `scripts/gate.py --audits-only`). An audit red
names its path, so it is attributed for free (`audit_offenders`): each member whose changed path a red audit's finding spells
drops to the next train with the audit and the line, the train is rebuilt from its base without it, and the audits run
again; a red no member's path explains is left to the gate and its bisection. `release` writes the gated tip as the report's
HEAD and lists the commits made on the train after its build (`**built:**` is the build's head).

THE GATE RED. A red train is bisected by halves (`bisect`): the first half of the members is gated as its own train
(`build --members`), GREEN means the red is in the second half, RED means the first; the search ends on ONE branch, which
drops to the next train (its implementer or a finisher fixes it) while the rest are re-gated as that next train. About
log2(N) gates for one red branch. `record` writes the train and its gates into landing_measure's train file, the figures
N is moved by.

THE SOLO REFUSAL. `enqueue.py land <branch>` refuses a branch that is no train while READY branches (not inside it) wait
(`solo_refusal`; the owner exempts one with `--solo "<reason>"`): a fix that lands alone pays a whole gate, review and
queue run beside branches that could share them.
"""
from __future__ import annotations

import argparse
import dataclasses
import json
import pathlib
import re
import subprocess
import sys
from typing import Callable, Iterable, Sequence

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.append(str(HERE.parent))  # scripts/, for standard_streams
import coord  # noqa: E402
import measured_params  # noqa: E402
import reports as reports_mod  # noqa: E402
from reports import Report, report_order, same_commit  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402
from gate_audits import AUDITS_VERDICT  # noqa: E402  (scripts/: the audits-only run's verdict line, kb/Work PB6401)

REPO = coord.REPO
#: The register: one file per entry (kb/Work PB5110), merged by plain git, so two branches that add entries share no file.
REGISTER = ("DEVLOG/", "kb/Work/")
TRAIN_PREFIX = "train-"
SOLO_EXEMPT = "--solo"
#: A built train's report waits under this suffix until its gate is GREEN (`release`): reports' readers glob `*-report.md`.
PENDING = ".pending"
GATE_PLACEHOLDER = ("NOT GATED YET: gate the train's worktree ONCE (`pwsh scripts/build-local.ps1 -Priority BelowNormal`), then "
                    "`python scripts/orchestrator/train.py release <train id>` publishes this report as DONE when the gate is GREEN.")


@dataclasses.dataclass(frozen=True)
class Ready:
    """A READY branch: its report, the branch tip its report describes, and the WORK files it changes."""
    branch: str
    report: Report
    tip: str
    files: frozenset[str]

    @property
    def lead(self) -> str:
        return self.report.lead


def work_files(paths: Iterable[str]) -> frozenset[str]:
    """`paths` without the register's (REGISTER): the files two branches may not share."""
    return frozenset(p.replace("\\", "/") for p in paths if not p.replace("\\", "/").startswith(REGISTER))


def newest_by_branch(reports: Sequence[Report]) -> dict[str, Report]:
    """{branch: its newest report} (report_order, the one order of reports), a report with no branch left out."""
    out: dict[str, Report] = {}
    for r in sorted(reports, key=report_order):
        if r.branch:
            out[r.branch] = r
    return out


def ready_branches(reports: Sequence[Report], tip_of: Callable[[str], str | None], landed: Callable[[str], bool],
                   changed: Callable[[str], Iterable[str]]) -> tuple[list[Ready], dict[str, str]]:
    """-> (the READY branches, oldest report first; {branch: why a READY report is no READY branch}). A branch is READY
    when its newest report says READY, the branch exists, its tip is the report's HEAD and is not on main: a READY report
    whose branch moved on (a resumed agent) or whose work landed is listed in the second value, never silently dropped."""
    ready: list[Ready] = []
    refused: dict[str, str] = {}
    for branch, rep in newest_by_branch(reports).items():
        if not rep.ready:
            continue
        tip = tip_of(branch)
        if tip is None:
            refused[branch] = "the branch does not exist"
        elif landed(branch):
            continue    # on main already: the train that carried it landed
        elif not rep.head or not same_commit(rep.head, tip):
            refused[branch] = f"the report's HEAD {(rep.head or 'none')[:12]} is not the branch tip {tip[:12]}: it describes no commit of it"
        else:
            ready.append(Ready(branch, rep, tip, work_files(changed(branch))))
    return sorted(ready, key=lambda r: report_order(r.report)), refused


def select_train(ready: Sequence[Ready], n: int) -> tuple[list[Ready], dict[str, str]]:
    """-> (the train: at most `n` pairwise file-disjoint READY branches, in order; {branch: why it waits}). A branch that
    shares a WORK file with one already chosen waits, naming the file and the branch; one past `n` waits for room."""
    chosen: list[Ready] = []
    taken: dict[str, str] = {}
    waits: dict[str, str] = {}
    for r in ready:
        clash = sorted(f for f in r.files if f in taken)
        if clash:
            waits[r.branch] = f"shares {clash[0]} with {taken[clash[0]]}: the next train"
        elif len(chosen) >= n:
            waits[r.branch] = f"past the train size {n}: the next train"
        else:
            chosen.append(r)
            taken.update({f: r.branch for f in r.files})
    return chosen, waits


def bisect_next(state: dict, green: bool | None) -> dict:
    """The bisection of a red train over its members, one gate at a time (`state`: {"members": [...], "lo": i, "hi": j},
    the members[lo:hi] known red; a fresh one is lo=0, hi=len). `green` is the result of the gate `bisect_next` asked for
    last (None on the first call). Returns the new state with `ask`: the members to gate next (the first half of the
    range), or `red`: the ONE branch the search ended on. GREEN first half: the red is in the second half; RED: in the
    first (the second half stays in the train and is re-gated with it). About log2(N) gates for one red branch."""
    members, lo, hi = state["members"], state["lo"], state["hi"]
    if not 0 <= lo < hi <= len(members):
        raise ValueError(f"the range [{lo}, {hi}) is not inside the {len(members)} members")
    if green is not None:
        mid = lo + (hi - lo + 1) // 2
        lo, hi = (mid, hi) if green else (lo, mid)
    out = {"members": members, "lo": lo, "hi": hi}
    if hi - lo == 1:
        return {**out, "red": members[lo]}
    return {**out, "ask": members[lo:lo + (hi - lo + 1) // 2]}


def waiting_ready(reports: Sequence[Report], tip_of: Callable[[str], str | None], landed: Callable[[str], bool],
                  changed: Callable[[str], Iterable[str]], inside: Callable[[str], bool] = lambda b: False,
                  excluding: Iterable[str] = ()) -> list[str]:
    """The READY branches waiting for a train, not counting `excluding` (the branch being landed) or any `inside(branch)`
    (a member the branch being landed already contains: it lands with that branch)."""
    ready, _ = ready_branches(reports, tip_of, landed, changed)
    skip = set(excluding)
    return [r.branch for r in ready if r.branch not in skip and not inside(r.branch)]


def is_train(branch: str, reports: Sequence[Report]) -> bool:
    """A TRAIN branch: named `train-<id>` (build) or the newest report of the branch carries a `Train:` header."""
    if branch.startswith(TRAIN_PREFIX):
        return True
    rep = newest_by_branch(reports).get(branch)
    return bool(rep and "train:" in rep.path.read_text(encoding="utf-8", errors="replace")[:2000].lower())


def solo_refusal(branch: str, waiting: Sequence[str], train: bool, exempt: str | None, exempt_lane: bool) -> str | None:
    """Why `enqueue.py land <branch>` is refused, or None (PB6357 item 3): the branch is no train and no exempt lane
    (`--lane`, `--fix-first`), READY branches wait, and the owner exempted nothing (`--solo "<reason>"`)."""
    if train or exempt_lane or exempt or not waiting:
        return None
    return (f"{len(waiting)} READY branch(es) wait for a train ({', '.join(sorted(waiting)[:5])}"
            f"{' ...' if len(waiting) > 5 else ''}) and {branch} is no train: a fix landing alone pays a whole gate, review and "
            f"queue run the train shares (kb/Work PB6357). Build the train (`python scripts/orchestrator/train.py build`), or, when "
            f"the owner says this one lands alone, pass {SOLO_EXEMPT} \"<the owner's words>\".")


# ── git ──────────────────────────────────────────────────────────────────────────────────────────────────────────
def git(*args: str, cwd: pathlib.Path | None = None) -> tuple[int, str]:
    """git in `cwd` (default the repository this module reads, REPO: a self-test points it at a scratch repository)."""
    p = subprocess.run(["git", *args], cwd=cwd or REPO, capture_output=True, text=True, encoding="utf-8", errors="replace")
    return p.returncode, (p.stdout + p.stderr).strip()


def tip_of(branch: str) -> str | None:
    rc, out = git("rev-parse", "--verify", "--quiet", f"refs/heads/{branch}^{{commit}}")
    return out if rc == 0 else None


def landed(branch: str) -> bool:
    rc, _ = git("merge-base", "--is-ancestor", f"refs/heads/{branch}", "origin/main")
    return rc == 0


def changed(branch: str) -> list[str]:
    rc, out = git("diff", "--name-only", f"origin/main...refs/heads/{branch}")
    return out.splitlines() if rc == 0 else []


def contained_in(branch: str, carrier: str) -> bool:
    rc, _ = git("merge-base", "--is-ancestor", f"refs/heads/{branch}", carrier)
    return rc == 0


def real_waiting(excluding: Iterable[str] = (), carrier: str | None = None, reports_dir: pathlib.Path | None = None,
                 coord_dir: pathlib.Path | None = None) -> list[str]:
    """waiting_ready over the real reports and repository; `carrier` is the branch being landed (a member it contains
    is not waiting)."""
    reps = reports_mod.load_reports(reports_dir or coord.reports_dir(), coord_dir)
    return waiting_ready(reps, tip_of, landed, changed, (lambda b: contained_in(b, carrier)) if carrier else (lambda b: False),
                         excluding)


def waiting_for(branch: str, worktree: pathlib.Path | None = None) -> tuple[list[str], bool]:
    """-> (the READY branches waiting for a train that landing `branch` does not contain, whether `branch` is a train): the
    real reading `enqueue.land` asks (step 0b). A report directory or a repository that cannot be read is no READY branch
    waiting: the refusal never stops a landing on a read that failed (the loop's other guards stand)."""
    reps = reports_mod.load_reports(coord.reports_dir(), None)
    return real_waiting(excluding=(branch,), carrier=branch), is_train(branch, reps)


def train_report(train_id: str, branch: str, worktree: str, base: str, head: str, wave: int, lead: str, k: int,
                 members: Sequence[Ready], dropped: dict[str, str], audits: str = "") -> tuple[str, str]:
    """-> (the report's file name, its text): DONE for the review lane, naming every member (the reviewer reads one diff of N
    fixes), with the `Train:` header the solo refusal reads, and `audits`, the verdict line of the audits-only run the
    build made on the merged train (`gate_audits`, kb/Work PB6401)."""
    name = f"w{wave}t{k}-{lead}-report.md"
    lines = ["DONE", f"# {lead} — train {train_id}: {len(members)} READY branches in one gate",
             f"**Status:** DONE · **Train:** `{train_id}` · **branch:** `{branch}` · **worktree:** `{worktree}` · "
             f"**base:** `{base[:12]}` · **HEAD:** `{head[:12]}` · **built:** `{head[:12]}`",
             "", "## Members",
             *(f"- `{m.branch}` ({m.report.lead}, report {m.report.path.name}, tip `{m.tip[:12]}`)" for m in members),
             "", "## Dropped to the next train",
             *([f"- `{b}`: {why}" for b, why in dropped.items()] or ["none"]),
             "", "## Audits before the gate", audits or "not run",
             "", "## Gate", GATE_PLACEHOLDER, ""]
    return name + PENDING, "\n".join(lines)


def release(pending: pathlib.Path, tested: Callable[[pathlib.Path, str, str], tuple[bool, str]]) -> pathlib.Path:
    """Publish a built train's report (kb/Work PB6357 review R1-2): `tested(worktree, head, base)` (-> (ok, the evidence line),
    `enqueue.tested_locally` in the real run) must find a GREEN gate record covering the train worktree's tip; then the
    `.pending` file is renamed to its report name with the evidence line in its Gate section. Raises SystemExit when the
    gate is not GREEN there: the train stays unreviewed and unlandable.
    ⛔ THE RELEASED HEAD IS THE GATED TIP (kb/Work PB6401): the report's `**HEAD:**` is rewritten to the tip the GREEN record
    covers, and a `## Commits on the train after its build` section lists every commit since the build's head (`**built:**`):
    a report whose HEAD is the build's while commits sit on top of it describes no commit of the tip, so the branch survey
    held the released train IN FLIGHT or DECISION and the review lane never saw it (2026-11-29, trains 20261129T010941Z and
    20261129T013226Z, both fixed by hand)."""
    text = pending.read_text(encoding="utf-8")
    m_wt = re.search(r"\*\*worktree:\*\* `([^`]+)`", text)
    m_base = re.search(r"\*\*base:\*\* `([^`]+)`", text)
    m_head = re.search(r"\*\*HEAD:\*\* `([^`]+)`", text)
    if not (m_wt and m_base and m_head and pending.name.endswith(PENDING) and GATE_PLACEHOLDER in text):
        raise SystemExit(f"{pending}: not an unreleased train report (no worktree, base, HEAD or gate placeholder)")
    built = (re.search(r"\*\*built:\*\* `([^`]+)`", text) or m_head).group(1)
    wt = pathlib.Path(m_wt.group(1))
    rc, head = git("rev-parse", "HEAD", cwd=wt)
    if rc:
        raise SystemExit(f"{wt}: no train worktree to read ({head})")
    ok, evidence = tested(wt, head, m_base.group(1))
    if not ok:
        raise SystemExit(f"NOT RELEASED: {evidence}")
    rc, log = git("log", "--format=- `%h` %s", f"{built}..{head}", cwd=wt)
    after = (log or "none") if rc == 0 else f"unreadable: the build's head {built} is not in the train's history ({log})"
    body = text.replace(GATE_PLACEHOLDER, f"GREEN: {evidence}")
    body = body.replace(m_head.group(0), f"**HEAD:** `{head[:12]}`", 1)
    body = body.replace("\n## Gate\n", f"\n## Commits on the train after its build\n{after}\n\n## Gate\n", 1)
    out = pending.with_name(pending.name[:-len(PENDING)])
    out.write_text(body, encoding="utf-8", newline="\n")
    pending.unlink()
    return out


def pending_report(train_id: str, reports_dir: pathlib.Path) -> pathlib.Path:
    """The `.pending` report of train `train_id` (SystemExit when there is none or more than one)."""
    found = [p for p in reports_dir.glob(f"w*-report.md{PENDING}") if f"**Train:** `{train_id}`" in p.read_text(encoding="utf-8")]
    if len(found) != 1:
        raise SystemExit(f"train {train_id}: {len(found)} unreleased report(s) in {reports_dir}, expected one")
    return found[0]


@dataclasses.dataclass(frozen=True)
class AuditRun:
    """One audits-only run (`gate.py --audits-only`, kb/Work PB6401) of a train's worktree: its verdict line (AUDITS_VERDICT,
    or "" when the run printed none), the audits it reports RED or HANG, and each audit's finding lines (its block less the
    lines that report a passed or reused self-test)."""
    verdict: str
    reds: tuple[str, ...]
    findings: dict[str, tuple[str, ...]]

    @property
    def green(self) -> bool:
        return self.verdict.startswith(AUDITS_VERDICT + "GREEN")


AUDIT_BLOCK = re.compile(r"^--- audit (.+?) \(\d+(?:\.\d+)?s\) ---$")
AUDIT_RED = re.compile(r"^=== (.+?): (?:RED|HANG) \(see above\) ===$")
#: A line of an audit's block that names a path without blaming it: a self-test that passed or was reused.
NOT_A_FINDING = re.compile(r":\s(?:GREEN|REUSED|PASS)\b")


def parse_audits(text: str) -> AuditRun:
    """The audits-only run's output, read: the gate prints each audit's block whole (`--- audit <NAME> (<s>s) ---`, then its
    output), each red one's `=== <NAME>: RED (see above) ===`, and the run its one verdict line."""
    blocks: dict[str, list[str]] = {}
    name: str | None = None
    reds: list[str] = []
    verdict = ""
    for line in text.splitlines():
        if (m := AUDIT_BLOCK.match(line)) is not None:
            name = m.group(1)
            blocks[name] = []
        elif (m := AUDIT_RED.match(line)) is not None:
            reds.append(m.group(1))
            name = None
        elif line.startswith(AUDITS_VERDICT):
            verdict = line
        elif name is not None and not NOT_A_FINDING.search(line):
            blocks[name].append(line)
    return AuditRun(verdict, tuple(reds), {r: tuple(blocks.get(r, ())) for r in reds})


def gate_audits(worktree: pathlib.Path, base: str) -> AuditRun:
    """THE TRAIN'S PRE-CHECK (kb/Work PB6401): the gate's audits alone on the merged train, from the train's OWN tree
    (`<worktree>/scripts/gate.py --audits-only --base <base>`: the audit set the train's gate will run), its output to a file
    and never a pipe (an orphaned grandchild holding a pipe blocks its reader, kb/Work PB5098)."""
    import tempfile  # noqa: PLC0415
    with tempfile.TemporaryFile("w+", encoding="utf-8", errors="replace", newline="\n") as fh:
        subprocess.run([sys.executable, str(worktree / "scripts" / "gate.py"), "--audits-only", "--base", base],
                       cwd=worktree, stdout=fh, stderr=subprocess.STDOUT)
        fh.seek(0)
        return parse_audits(fh.read())


def audit_offenders(run: AuditRun, paths: dict[str, Iterable[str]]) -> dict[str, str]:
    """{member: why} — the members of a train whose audit run is RED that introduced what it names (kb/Work PB6401): a member
    is an offender when a finding line of a red audit names a path the member changes (`paths`: {member: every path it
    changes against the train's base, the register's included}). An audit red is a fact about a named path, so it is
    attributed for free, where a bisection would cost about log2(N) gates and drop a member at the end of it. A red no
    member's path explains (main's own, a prerequisite, a self-test failing on a file nobody changed) attributes nobody:
    the gate and its bisection decide it."""
    out: dict[str, str] = {}
    for audit in run.reds:
        for line in run.findings.get(audit, ()):
            flat = line.replace("\\", "/")
            for member, changed_paths in paths.items():
                hit = next((p for p in changed_paths
                            if re.search(r"(?<![\w./-])" + re.escape(p) + r"(?![\w/-])", flat)), None)
                if hit is not None and member not in out:
                    out[member] = (f"AUDIT RED before the train's gate (kb/Work PB6401): {audit} names {hit}, which it "
                                   f"changes: `{line.strip()[:200]}`. Fix it on the branch (`python scripts/gate.py "
                                   f"--audits-only` GREEN), then the next train")
    return out


def build(ready: Sequence[Ready], train_id: str, worktree: pathlib.Path, wave: int, k: int,
          reports_dir: pathlib.Path, audits: Callable[[pathlib.Path, str], AuditRun] = gate_audits,
          ) -> tuple[str, list[Ready], dict[str, str]]:
    """Make the train branch `train-<id>` in `worktree` from origin/main, merge `ready` into it, drop each member whose
    merge conflicts, run the gate's audits on the merged train (`audits`, the pre-check) and drop each member a red audit
    names (`audit_offenders`: the train is rebuilt from its base without it and the audits run again), write the train's
    report; -> (the branch, the merged members, {dropped branch: why}). A red no member explains is left to the gate."""
    branch = f"{TRAIN_PREFIX}{train_id}"
    _, base = git("rev-parse", "origin/main")
    rc, out = git("worktree", "add", "-b", branch, str(worktree), base)
    if rc:
        raise SystemExit(f"git worktree add failed: {out}")
    dropped: dict[str, str] = {}
    candidates = list(ready)
    while True:
        merged = _merge_members(candidates, train_id, worktree, dropped)
        if not merged:
            raise SystemExit("no member merged: nothing to build")
        run = audits(worktree, base)
        offenders = {} if run.green else audit_offenders(run, {m.branch: _changed_since(base, m.tip) for m in merged})
        if not offenders:
            break
        dropped.update(offenders)
        candidates = [m for m in merged if m.branch not in offenders]
        rc, out = git("reset", "-q", "--hard", base, cwd=worktree)   # the train's own new worktree, back to its base
        if rc:
            raise SystemExit(f"the train could not be rebuilt without {', '.join(offenders)}: {out}")
    _, head = git("rev-parse", "HEAD", cwd=worktree)
    audit_line = run.verdict or "the audits-only run printed no verdict line: the gate decides"
    if not run.green and run.verdict:
        audit_line += " — no member's path explains it: the gate (and its bisection) decides"
    name, text = train_report(train_id, branch, str(worktree), base, head, wave, merged[0].lead, k, merged, dropped,
                              audit_line)
    (reports_dir / name).write_text(text, encoding="utf-8", newline="\n")
    return branch, merged, dropped


def _merge_members(members: Sequence[Ready], train_id: str, worktree: pathlib.Path, dropped: dict[str, str]) -> list[Ready]:
    """Merge `members` into the train's worktree in order (a merge commit each); a member whose merge conflicts is aborted
    and recorded in `dropped`. -> the members that merged."""
    merged: list[Ready] = []
    for m in members:
        rc, out = git("merge", "--no-ff", "-m", f"Train {train_id}: merge {m.branch} ({m.lead})", m.branch, cwd=worktree)
        if rc:
            git("merge", "--abort", cwd=worktree)
            dropped[m.branch] = f"its merge conflicts ({out.splitlines()[0] if out else 'no detail'}): the next train"
        else:
            merged.append(m)
    return merged


def _changed_since(base: str, tip: str) -> list[str]:
    """Every path `tip` changes against `base` (the register's included: an audit reads kb/Work and DEVLOG too)."""
    rc, out = git("diff", "--name-only", f"{base}...{tip}")
    return out.splitlines() if rc == 0 else []


def fixes_of(members: Sequence[Ready], cdir: pathlib.Path) -> int:
    """The fixes a train carries: the notes its members' reports answer (reports.answered_notes over the dispatch ledger's
    groups), at least one per member."""
    groups = coord.ledger_groups(cdir)
    return sum(max(1, len(reports_mod.answered_notes(m.report, groups))) for m in members)


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    sub = ap.add_subparsers(dest="action", required=True)
    p = sub.add_parser("plan", help="the READY branches and the train they make")
    p.add_argument("--n", type=int, help="the train size (default: measured_params.train_n)")
    b = sub.add_parser("build", help="build the train branch and its report")
    b.add_argument("--n", type=int)
    b.add_argument("--id", help="the train id (default: the UTC time)")
    b.add_argument("--worktree", help="the train's worktree (default: <repo>/.claude/worktrees/train-<id>)")
    b.add_argument("--members", help="comma-separated READY branches to build (a bisection's subset), instead of the plan")
    rel = sub.add_parser("release", help="publish a gated train's report (the gate must be GREEN at the train's tip)")
    rel.add_argument("train")
    q = sub.add_parser("bisect", help="the next subset to gate for a red train, or its red branch")
    q.add_argument("state", help="the bisection's state file (created from --members on the first call)")
    q.add_argument("--members", help="the red train's members, comma-separated (first call)")
    g = q.add_mutually_exclusive_group()
    g.add_argument("--green", action="store_true", help="the gate asked for last was GREEN")
    g.add_argument("--red", action="store_true", help="the gate asked for last was RED")
    r = sub.add_parser("record", help="record a train in landing_measure's train file")
    r.add_argument("train")
    r.add_argument("--outcome", choices=("green", "red"), required=True)
    r.add_argument("--bisect-gates", type=int, default=0)
    r.add_argument("--tokens", type=int)
    w = sub.add_parser("waiting", help="the READY branches waiting for a train")
    w.add_argument("--except", dest="skip", action="append", default=[])
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    if a.action == "bisect":
        path = pathlib.Path(a.state)
        if path.exists():
            state = json.loads(path.read_text(encoding="utf-8"))
        elif a.members:
            ms = [m for m in a.members.split(",") if m]
            state = {"members": ms, "lo": 0, "hi": len(ms)}
        else:
            ap.error("a first bisect call needs --members")
        out = bisect_next(state, True if a.green else False if a.red else None)
        path.write_text(json.dumps(out), encoding="utf-8", newline="\n")
        print(f"RED BRANCH: {out['red']}" if "red" in out else "GATE THESE: " + ",".join(out["ask"]))
        return 0
    if a.action == "release":
        import enqueue  # noqa: PLC0415  (the one reader of the gate record a landing reads; it imports this module)
        out = release(pending_report(a.train, coord.reports_dir()),
                      lambda wt, head, base: (lambda t: (t.ok, t.text))(enqueue.tested_locally(wt, head, base)))
        print(f"=== TRAIN {a.train}: RELEASED as {out.name} (DONE, gate GREEN at its tip) ===")
        return 0
    if a.action == "record":
        import landing_measure  # noqa: PLC0415  (writes the record; imported only here)
        rec = landing_measure.record_train(cdir, a.train, outcome=a.outcome, bisect_gates=a.bisect_gates, tokens=a.tokens)
        print(f"train {rec['train']}: {rec['outcome']}, {rec['gates']} gate(s) for {rec['fixes']} fix(es)")
        return 0
    reps = reports_mod.load_reports(coord.reports_dir(), cdir)
    ready, refused = ready_branches(reps, tip_of, landed, changed)
    if a.action == "waiting":
        for br in waiting_ready(reps, tip_of, landed, changed, excluding=a.skip):
            print(br)
        return 0
    trains = measured_params.read(cdir / measured_params.TRAIN_FILE)
    n, why = (a.n, "given") if a.n else measured_params.train_n(coord.rules()["train"], trains)
    chosen, waits = select_train(ready, n)
    if a.action == "plan":
        print(f"train size N={n}: {why}")
        print(f"{len(ready)} READY branch(es); the train takes {len(chosen)}: " + ", ".join(c.branch for c in chosen))
        for br, w_ in {**refused, **waits}.items():
            print(f"  waits: {br}: {w_}")
        return 0
    if a.members:
        wanted = [m for m in a.members.split(",") if m]
        by = {r_.branch: r_ for r_ in ready}
        missing = [m for m in wanted if m not in by]
        if missing:
            raise SystemExit(f"not READY branches: {', '.join(missing)}")
        chosen = [by[m] for m in wanted]
    if not chosen:
        print("=== TRAIN: NOTHING READY ===")
        return 1
    import time  # noqa: PLC0415
    tid = a.id or time.strftime("%Y%m%dT%H%M%SZ", time.gmtime())
    wt = pathlib.Path(a.worktree) if a.worktree else REPO / ".claude" / "worktrees" / f"{TRAIN_PREFIX}{tid}"
    wave = max(c.report.wave for c in chosen)
    k = 1 + sum(1 for p_ in coord.reports_dir().glob(f"w{wave}t*-report.md*"))
    branch, merged, dropped = build(chosen, tid, wt, wave, k, coord.reports_dir())
    import landing_measure  # noqa: PLC0415  (the train's record: N in force, size, fixes; the gate patches its outcome)
    landing_measure.record_train(cdir, tid, n_cap=n, size=len(merged), fixes=fixes_of(merged, cdir),
                                 members=[m.branch for m in merged], dropped=sorted(dropped))
    print(f"=== TRAIN {tid}: {branch} in {wt}: {len(merged)} merged, {len(dropped)} dropped; gate it ONCE: "
          f"pwsh scripts/build-local.ps1 -Priority BelowNormal, then `train.py release {tid}` ===")
    for br, w_ in dropped.items():
        print(f"  dropped: {br}: {w_}")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
