---
name: session-start
description: Use at the start of every WiseOwl COBOL session, and whenever asked "where are we", "what is next", or "what is the current state" - reads the one live-state SSOT, runs the mechanical probe, and confirms the gate baseline before any code change.
---

# Session start

Live state is **computed, never remembered**. Memory and any status line written in a doc may be stale; these three
steps are not.

## 1. Ask the work register what to do — `kb/Work/`

⛔ **THE WORKLIST IS `kb/Work/`, NOT plan §0, AND NOT ANY OTHER FILE (CLAUDE.md rule 8).**

```
python scripts/spec/work.py next     # the ranked list; session-probe prints it too
python scripts/spec/work.py check    # the register is well-formed
```

The other views are subcommands, each with `--json` and `--top N`: `work.py blocked` · `unharmed` (open, no harm flag
set) · `analyses` · `landed` (finished defects and the rows each closed) · `upstream` · `stats`. `next` (Fix next) =
open, not process-only, not blocked, and carrying a harm flag (`work.HARM_FLAGS`: wrong answer, crash, rejects legal
source, under-rejects, misleading diagnostic), or a ready prerequisite of such a note, which carries the harm it unblocks
(`work.inherited_harm`) — ranked by what a defect DOES to a user's program, never by its severity label. Two defects can both be
`[MAJOR]` and only one of them returns a wrong answer.

⛔ **KEEP IT CURRENT IN THE SAME CHANGE SET AS THE WORK.** A landed fix flips its note's `status` in the commit
that lands it. A newly found defect becomes a `kb/Work/` note *before* it becomes a DEVLOG paragraph. **Do not
start a list anywhere else** — overlapping registers drift apart and each claims to be canonical.

## 2. Read plan §0 — live state, gates and owner decisions

`docs/REARCHITECTURE_PLAN.md` §0. It owns: where we are, the gates, the open GAPs, owner decisions and
the campaign narrative. ⛔ **It does NOT own a worklist — `kb/Work/` does, and §0 must never regrow one.** **Trust §0 over any status written anywhere else, including memory and this skill.**

## 3. Run the probe — never hand-read what a script computes

```
python scripts/session_probe.py
```

Reports branch · dirty/unpushed · mailbox (this session's lane, open messages, and whether IT has an inbox watcher armed)
· memory-index size · next-free diagnostic code · VCR todo count · corpus counts · inventory GAP.

Reading its output:
- **`⛔ mailbox (<lane>) … NO watcher armed for this session`** — act on the inbox (`python
  scripts/orchestrator/mailbox.py list --inbox <lane>`), then arm the watcher the line names as a BACKGROUND Bash task,
  and re-arm it each time it fires. Only this session can arm it: its exit is what wakes this session.
  The Stop hook `inbox_guard.py` refuses the turn's end while it is unarmed. The watcher fires only
  on NEW messages, so it stays armed beside one you have seen and cannot close yet.
- **`stops  : ⛔ … older than 24 h`** — a stop file halts whatever reads it until someone removes it.
  Remove a stale one, unless it is the owner's; if you cannot tell, ask the owner. Never start the loop or a fleet past it unread.
- **`restart: ⛔ … it killed N session(s) nobody resumed`** — the host restarted (`scripts/host_restarts.py`: each
  restart of the last 72 h, its cause from the Windows System log) while those sessions ran. Every agent of that moment
  died without a report: read their stale locks and DECISION rows as killed work, and pick each up from its worktree,
  WIP commits and checkpoint before planning anything new. An `unexpected` restart (no clean shutdown) is the host
  failing: say so to the owner.
- **`memory index: <chars>`** — the auto-memory `MEMORY.md` rides every turn of every session and agent, so it is capped
  at 6,000 chars. On `⛔ … OVER THE CAP`, move the dated decisions, resume notes and lane handoffs to
  `project_history_index.md`, one line each, and keep only the anchors, the START HERE lines and the standing rules.
- **`⚠ UNEXPECTED BRANCH`** — expected is `phase-14` or `main`. Stop and ask before working on another.
- **`⚠ DIRTY TREE`** — commit or explain before proceeding. Never start new work on top of unexplained changes.
- **`diag`** — claim the next diagnostic code from `next free`, never by reading a list. `src-grep max >= catalog max`
  is the expected steady state; **catalog above src is the real anomaly** (an orphan descriptor) — reconcile it
  before allocating.
- **`invent`** — the traceability inventory GAP count is the P14 burn-down metric. "not built yet" means the
  denominator does not exist and no conformance percentage can be quoted.

## 3b. Act on the TOOLING block (kb/Work R49) — the same hook prints it after the probe

`scripts/hooks/tooling_check.py` checks every adopted capability instead of assuming it: the Workflow opt-in, the
role agents and skills (every `.claude/agents/`, `skills/` and `commands/` frontmatter must PARSE as YAML and name
itself, or Claude Code never loads it), the guard hook, the telemetry sink, the C# LSP and the
weekly `/skill-doctor` review. Each line is `OK`, `REPAIRED` (fixed automatically, no permission needed), `N/A`, or
**`ASK-OWNER`** — ⛔ **ask the owner about every `ASK-OWNER` line NOW, one bare AskUserQuestion each; never skip one**
(owner decision: permission-gated features must trigger a query, not silently go unused). Rerun it by hand with
`python scripts/hooks/tooling_check.py`.

## 4. Confirm the battery baseline before changing code

Plan §0 "Gates" carries the last known-green counts. If the last session ended mid-batch, re-confirm green before
building on it — see the `gate` skill.

## Before the session ends

Update the `kb/Work/` notes you touched, update §0 (live state only), and add a `DEVLOG/` entry per landing on main (owner decision, kb/Work PB3025; `devlog.py check`, one of the landing checks (`enqueue.py checks`), refuses a
landing without one). Commit and push
every checkpoint.

## What NOT to do here

- Do not summarize the plan back to the owner unless asked. Read it and start working.
- Do not ask "what would you like to work on?" — `python scripts/spec/work.py next` is the answer.
