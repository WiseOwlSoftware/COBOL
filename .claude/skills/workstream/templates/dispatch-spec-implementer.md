DISPATCH SPEC — wave {wave} ({letter}), {group}: {notes}
This spec is the GROUP's own: its notes, files and orientation. Every standing rule (the work's order, the checkpoint, the
spec, the citations, the goldens, the register, the DEVLOG, the review lenses, the report) is in your agent definition
`.claude/agents/cobol-implementer.md`, stated once; CLAUDE.md and `.claude/skills/workstream/templates/MANDATORY-PRACTICES.md`
bind you too. Work ONLY in your isolated worktree of E:\COBOL, never in E:\COBOL itself; never commit to main; do not push.
Base: your worktree is cut from current main ({base}). Where the standard leaves a choice to the implementor, CLAUDE.md rule 1's
precedence decides it (ISO → GnuCOBOL → IBM/Micro Focus), and the owner's decision named below is the answer.

Codes allocated: {codes}, in order; list the ones you use and RETURN the ones you do not.
Report: {reports}\{slug}-{lead}-report.md   (the ONE reports directory the enqueue unit reads, whatever this wave's scratch; wave-prefixed, so a later agent never overwrites an earlier report)
⛔ WRITE THE REPORT WITH THE Write TOOL, never a shell redirect or heredoc: the report lies outside your
worktree, and the worktree-isolation guard REFUSES a shell command that writes there. A refused command did not run. Then
`test -f` the report path, and return only once it exists.
Scratch:  {S}\{slug}\   (YOURS ALONE, MANDATORY-PRACTICES P16: create it, and write every helper script, probe, batch, log and commit-message file you keep outside
your worktree ONLY there, never in the session scratchpad your environment notes name, which every agent of the session shares)
Report your ACTUAL branch (`git branch --show-current`), and write `**account:** `{account}`` in your Status line: the account that dispatched you runs your branch start to finish, and a report with no owner is refused by every lane.
{pred}
THE GROUP IS ONE ROOT: {root}. Your contract is each note's `kb/Work/<id>.md` on your tree — {files} — read whole, each with
its addenda `kb/Work/<id>/*.md` when that directory exists, with the notes they link: they carry the forensic detail, the
citations, the probes and the CODE SITES.

ORIENTATION, COMPUTED FOR THIS GROUP (`python tools/claude-skills/skills/agent-fleet/references/orient.py <the group's files>`,
run by the renderer; a fresh worktree has no submodules: `git submodule update --init tools/claude-skills` once). Read only the
line ranges it points you to, and use `python scripts/spec/where.py <clause>` for a rule no note locates; do not re-survey the codebase.
{orient}

{body}

THE GATE IS A TRAIN'S, NOT YOURS (kb/Work PB6357): you do NOT run the whole-population gate. Run the targeted tests that cover
what you changed and the cheap audits your agent definition lists, then, LAST, on your committed head with nothing uncommitted, `python scripts/preflight.py` (the gate's preflight classes, the drift stage: every `*DriftTests` and `*RatchetTests` class, and on a diff the Conformance target reads beyond a suite case's own files the Conformance classes outside the suite's judgement) and `python scripts/gate.py --audits-only`
(the gate's own audit set): only when it prints `=== GATE AUDITS: GREEN` do you report `READY` (your report's first
line and Status), quoting that line in its Gate section; a member an audit red names is dropped from its train. Then
stamp it, the LAST thing you run: `python scripts/orchestrator/ready.py stamp <report>` must print `=== READY STAMP:
WRITTEN`. A train carries only a READY report stamped at its HEAD; one left unstamped the train lane stamps first, and a
red a finding ties to a path the branch changes turns the report SPLIT under `## Ready stamp RED at <head>` with the
reds (a red not shown to be the branch's turns nothing back: the lane parks the stamp and tells its account). The
train step merges the READY branches of this wave into one train, gates it once, has it reviewed once and lands it once. A group
whose pred above tells you to re-gate a branch (a review finding on a train) gates exactly as that pred says.

⛔ GRACEFUL STOP: before EACH new step check for TWO files, the owner's global stop {global_stop} and this fleet's own
stop {stop_file}; if EITHER exists, checkpoint-commit, write STATUS.md NEXT and your report, and return status SPLIT.
Never start a build once one exists. No other STOP file is yours (another session's fleet stop is not).
Turn cap {turn_cap} — at the cap, checkpoint, write NEXT, return SPLIT; if the group proves to be two mechanisms, finish the first at its
root, checkpoint at the note boundary, and return SPLIT at about seven-eighths of the cap.
{linux_gate}
