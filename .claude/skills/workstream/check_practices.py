#!/usr/bin/env python3
"""Fail when a brief or a rendered dispatch spec drops a MANDATORY practice (templates/MANDATORY-PRACTICES.md).

    python .claude/skills/workstream/check_practices.py              # every brief in templates/
    python .claude/skills/workstream/check_practices.py <spec.txt…>  # rendered implementer specs
    python .claude/skills/workstream/check_practices.py <groups.json> <spec.txt…>  # + the same-member rule (O2)

A practice that lives only in a scratchpad or a transcript is forgotten by the next session (owner 2026-09-23);
this check is what keeps "automatic" true.
"""
import json, pathlib, re, subprocess, sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / 'scripts' / 'orchestrator'))
import coord  # noqa: E402  (the one definition of the reports directory)
import once_rule  # noqa: E402  (THE once rule: a sentence, its test and its repair, kb/Work PB4419)
sys.path.insert(0, str(HERE.parents[2] / 'scripts' / 'arch'))
import inflight  # noqa: E402  (hold: the same-member rule of O2, kb/Work PB4452)
sys.path.append(str(pathlib.Path(__file__).resolve().parents[3] / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
from test_population import GATED_ASSEMBLIES  # noqa: E402  (the gate writes one `<assembly>.trx` per entry)
T = HERE / 'templates'
AGENTS = HERE.parents[1] / 'agents'   # .claude/agents: the implementer's standing rules (PB6357 item 4)
POINTER = 'MANDATORY-PRACTICES.md'

# Every brief that lands a branch: PB3023 — the ONE landing step is `enqueue.py land` (no lander, no hand pull request), and
# a permission refusal of it is handed off as READY-TO-LAND, never retried or routed around (PB2601, L13).
LANDS = [r'enqueue\.py land', r'READY-TO-LAND <this worktree> <branch>|READY-TO-LAND <worktree> <branch>']

# The implementer template's `Scratch:` line (kb/Work PB4466, MANDATORY-PRACTICES P16): the wave's scratch plus the group's
# slug, which the agent alone writes to. A rendered spec carries the same line with the paths filled (RENDERED_SCRATCH).
TEMPLATE_SCRATCH = r'(?m)^Scratch:  \{S\}\\\{slug\}\\ +\(YOURS ALONE, MANDATORY-PRACTICES P16'

# PB4888 (I12): a finisher's gate follows the tests that cover its change and carries the fix class, in every place a
# finisher is told how: the finisher brief, the rolling wave's gate finisher prompt and the practices file.
FIX_GATE_PRACTICE = r'MANDATORY-PRACTICES I12.*?dotnet test --filter'
FIX_GATE_ENV = r"COBOL_GATE_CLASS = 'fix'"

# role → (file, required patterns). Every brief must point at the practices file; the patterns are the practices
# that are cheapest to lose silently.
BRIEFS = {
    # PB3023: a finisher takes ONE branch enqueue.py stopped on (or the queue bounced), fixes and gates it, and returns
    # DONE: its commits are reviewed on the branch before the new tip lands (I10, L9: enqueue.py's exit 11)
    'finisher-brief.md': [r'claude-skills', POINTER, r'STOP', r'until grep -q', r'STATUS-AT:', r'build-local\.ps1 -Priority BelowNormal',
                          r'BUILD-LOCAL GATE: ', r'FIX WHAT YOU FIND', r'=== ENQUEUE: ', r'DO NOT LAND IT YOURSELF',
                          r'exit 11',
                          # the owner's exception-path test rule: a POINTER to its one home, never a second case list
                          r'SORT AND FILE I/O TESTS \(MANDATORY-PRACTICES I11', r'the I11 row of `templates/MANDATORY-PRACTICES\.md`',
                          # PB4473 (P16): the finisher writes in its own scratch directory, never the session scratchpad
                          r'YOUR SCRATCH DIRECTORY is the one your prompt names \(MANDATORY-PRACTICES P16',
                          FIX_GATE_PRACTICE, FIX_GATE_ENV],  # PB4888 (I12)
    # I11: the report records the exception-path tests, so the reviewer has one place to read them
    'implementer-report-template.md': [r'## Owner test requirement \(MANDATORY-PRACTICES I11\)', r'READY'],
    # the lanes MANDATORY-PRACTICES I10 does not review name themselves at the landing (enqueue.py UNREVIEWED_LANES)
    'golden-lane-brief.md': [r'claude-skills', POINTER, r'build-local\.ps1 -Priority BelowNormal', *LANDS,
                             r'enqueue\.py land <your branch> --lane golden',
                             r'compare_oracle'],  # L11 (PB3107): a golden lane's ADDED cases, compared against its base
    'registrar-brief.md': [r'claude-skills', POINTER, r'code site', *LANDS, r'enqueue\.py land <your branch> --lane registrar'],
    # PB2483: a stop is scoped; every workflow names the owner's global stop AND the fleet's own.
    'wf_lane3_adjudicate.js': [r'claude-skills', r'args\.stopFile', r'args\.globalStopFile', r'GRACEFUL STOP', r'CHECKPOINT PER RULE', r"model: 'opus'", r"agentType: 'cobol-adjudicator'", r"agentType: 'cobol-refuter'"],
    'wf_lane3_refute.js': [r'claude-skills', r'args\.stopFile', r'args\.globalStopFile', r'GRACEFUL STOP', r"model: 'opus'", r"agentType: 'cobol-refuter'"],
    # PB2558-PB2561 (the R2 adversarial review): per-decision JSON lines, the scoped stops, the read-only reviewer role,
    # the completeness pass, the examined null and the three-lens skeptics, decided on disk by r2_collect.py.
    'wf_r2_review.js': [r'claude-skills', r'args\.stopFile', r'args\.globalStopFile', r'GRACEFUL STOP', r'CHECKPOINT PER DECISION',
                        r"agentType: 'cobol-reviewer'", r'r2_collect\.py', r'null-check', r'LENSES',
                        # the w1034 refuter's C2: the launch state is the PAIR's, from disk, through one tool
                        r'planOf', r'--launch', r'--status', r'--append',
                        # PB2707: the launch is launch.js, the template with its plan from disk; nothing is transcribed
                        r'launch\.js', r'const A = args'],
    # kb/Work PB3777: the implementer's ONE instruction file. The fix-lane brief and the generic implementer brief are folded into
    # this spec and deleted, so the patterns they carried are carried here: a practice the fold dropped is RED, never silent (O1).
    # P4: the stamped handoff (kb/Work/PB1698) — STATUS.md names the commit it describes; a resumer reads the delta.
    # PB1721: the gate is the ORDERED gate — `build-local.ps1 -Priority BelowNormal`; PB4328: the whole population; PB3022: one shape.
    'dispatch-spec-implementer.md': [r'claude-skills', POINTER, r'\{global_stop\}', r'\{stop_file\}',
                                     r'\{reports\}',  # PB2980: the report goes in coord.reports_dir(), never the wave's scratch
                                     r'WRITE THE REPORT WITH THE Write TOOL',  # PB4900: a shell write outside the worktree is refused
                                     TEMPLATE_SCRATCH,  # PB4466: the agent's own directory, written to and nowhere else
                                     r'where\.py', r'orient\.py', r'\{orient\}',  # PB6357 item 4: the planner-computed orientation
                                     r'Turn cap \{turn_cap\}',  # PB3701: read from the agent's maxTurns, never typed
                                     r'\{linux_gate\}',
                                     # PB6357 item 1: the implementer runs no whole-population gate; it reports READY for a train
                                     r'THE GATE IS A TRAIN\'S, NOT YOURS', r'report `READY`',
                                     r'scripts/preflight\.py',  # PB6889: the gate's preflight classes, run before READY
                                     # PB6357 item 4: the standing rules live ONCE, in the agent definition
                                     r'\.claude/agents/cobol-implementer\.md'],
    # PB6357 item 4: the implementer's STANDING rules, stated once in its agent definition (a rendered spec carries only the group's own)
    'cobol-implementer.md': [r'claude-skills', POINTER, r'until grep -q', r'drift_rules\.py', r'semgrep/verify\.py', r'cite\.py --check',
                             r'code site', r'Conformance\.trx', r'STATUS-AT:', r'status_delta\.py',
                             # the checkpoint's staged-conflict assertion and tracked-STATUS.md drop, the stash ban, the re-probe, the
                             # sibling sweep, the register's verdict batch and back-link, the diagnostic catalog
                             r'git grep --cached', r'git reset -q -- STATUS\.md', r'git stash', r'RE-PROBE FIRST',
                             r'SIBLING SWEEP', r'record_verdicts\.py', r'closes_rows', r'DiagnosticCatalog',
                             r'FIX WHAT YOU FIND',  # I9
                             r'LSP',  # P13: act on the language server's diagnostics
                             r'MANDATORY-PRACTICES I10',  # PB3027: reviewed on the branch (or on the train that carries it)
                             # I11: the owner's SORT and file I/O exception-path test rule (2026-10-17), as a POINTER to its one home
                             r'MANDATORY-PRACTICES I11', r'the I11 row of',
                             # PB6357 items 1 and 4: the whole-population gate is a train's; the skills are read by need
                             r'you do NOT run the whole-population gate', r'`READY`',
                             r'scripts/preflight\.py', r'PREFLIGHT: GREEN',
                             r'READ THE SKILLS YOUR GROUP NEEDS'],   # PB6889: the preflight, LAST, on the committed head
    # O2: the standard fix-lane dispatch — rolling pool, dependency successors (no hold), the graceful STOP, and the explicit
    # final StructuredOutput reminder (three agents in waves 65-67 ended without it and stranded finished branches).
    # PB1703 / PB1704: a dead agent (rejection) and a hung agent (ceiling) must not hold the wave.
    'wf_rolling_wave.js': [r'args\.stop_file', r'args\.global_stop', r"agentType: 'cobol-implementer'", r'StructuredOutput',
                           # PB3381: no hold; a (dependency) successor starts once its predecessor's result is in
                           r'g\.after', r'!!byLetter\[g\.after\]', r'status_delta\.py', r'withCeiling\(',
                           r"status: 'NO-RESULT', error",
                           # PB6580 (PB3023, PB3103): the wave starts no lander and no reviewer; each READY or DONE return
                           # wakes the loop's landing driver, whose lanes gate, review and land it
                           r'STARTS NO LANDER AND NO REVIEWER', r'landing_driver\.py wake',
                           r"HANDED = \['READY', 'DONE', 'DISCHARGED'\]", r'r = await handOff\(g, await runGroup\(g\)\)',
                           # PB4888 (I12): the gate finisher's prompt carries FIX_GATE_LINE, the targeted tests first and the fix gate
                           r'(?s)GATE FINISHER.*?FIX_GATE_LINE \+ `Re-gate',
                           FIX_GATE_PRACTICE, FIX_GATE_ENV],
    # O8: every fleet workflow runs with the stall watchdog beside it (PB1704).
    'MANDATORY-PRACTICES.md': [r'stall_watch\.py', r'linux-gate\.sh', r'I9', r'dispatch_guard\.py', r'prune_worktrees\.py',  # O8; PB1732; I9, O9, O10
                               r'STOP-<scope>',  # P3, PB2483: the scoped stop
                               r'set-cap',  # PB2514 (one shared cap)
                               # PB2600 (O10: the owner's branch rule; nothing archived, abandon by a recorded
                               # decision); PB2602 (O11: one landing queue); PB2601 (L13: the landing hand-off)
                               r'NO BRANCH IS LEFT UNDECIDED', r'--abandon', r'ONE LANDING PATH', r'coord\.py loop-state',
                               r'READY-TO-LAND <worktree> <branch>', r'enqueue\.py land',  # PB3023
                               r'I10', r'review_findings\.py', r'WAITING FOR REVIEW',  # PB3027: review on the branch
                               r'\| I11 \|',  # the owner's SORT and file I/O exception-path test rule (2026-10-17)
                               r'\| I12 \|', FIX_GATE_ENV,  # PB4888: the finisher's targeted tests and its fix gate
                               r'\| P17 \|.*?run_probe\.py',  # PB5764: no recursive delete of a variable path
                               r'\| P18 \|.*?Stop-Process -Id'],  # PB6034: no kill by process name
}
# Prompts that live in code, not in a template (kb/Work PB4473): the loop's review lane builds its agents' prompts in
# review_lane.py (its reviewer, conflict finisher and findings finisher, the loop's only branch reviewer and review finisher since
# kb/Work PB6580), and each must tell the agent its own scratch directory (MANDATORY-PRACTICES P16). Path (from the repo root) -> patterns.
CODE_PROMPTS = {
    # PB4888 (I12): the planner's review-FINDINGS finisher is told its targeted tests and its fix gate by groups.FINDINGS_ANSWER
    'scripts/orchestrator/groups.py': [r'MANDATORY-PRACTICES I12', r'run the targeted tests', FIX_GATE_ENV],
    'scripts/orchestrator/review_lane.py': [r'YOUR SCRATCH DIRECTORY is \{r\[\'scratch\'\]\} \(MANDATORY-PRACTICES P16',
                                            r'(?s)def review_prompt.*?scratch_line\(r\).*?def finisher_prompt.*?scratch_line\(r\).*?def findings_prompt.*?scratch_line\(r\).*?def claude_argv'],
}
# The group slug is w<wave><letter>, optionally followed by a successor ordinal (w68v2 = the second link of a dependency
# chain, after group V), so the report path stays wave-and-group prefixed.
# A RENDERED spec names the two stop files themselves (PB2483): the owner's global `...\scratch\STOP` and the fleet's own
# `...\STOP-<scope>`, never a bare shared `{S}\STOP` that another session's wind-down would trip.
RENDERED_STOPS = [r'scratch[\\/]STOP(?![-\w])', r'[\\/]STOP-' + coord.STOP_SCOPE.pattern]   # the scope: coord's one rule
# A RENDERED spec's report path is in THE reports directory (coord.reports_dir(), kb/Work PB2980), the only one the land
# unit and prune_worktrees.py read: wave 1055's scratch was its own folder, and its six reports were never seen.
RENDERED_REPORT = re.escape(str(coord.reports_dir())) + r'\\w\d+[a-z]\d*-PB\d+-report\.md'
# A RENDERED spec's `Scratch:` line names the agent's OWN directory, the wave's scratch plus the group's slug (kb/Work PB4466,
# MANDATORY-PRACTICES P16): a bare wave scratch, like the session's, is shared by every agent that writes a `callers.py` there.
RENDERED_SCRATCH = r'(?m)^Scratch:  \S[^\n]*\\w\d+[a-z]\d*\\ +\(YOURS ALONE, MANDATORY-PRACTICES P16'
# A RENDERED spec's `Turn cap` is the implementer's maxTurns (kb/Work PB3701), the number the harness enforces.
RENDERED_TURN_CAP = rf'Turn cap {coord.agent_turn_cap("cobol-implementer")} —'
SPEC = [p for p in BRIEFS['dispatch-spec-implementer.md']
        if p not in (r'\{global_stop\}', r'\{stop_file\}', r'\{reports\}', r'\{linux_gate\}', r'\{orient\}', r'Turn cap \{turn_cap\}',
                     TEMPLATE_SCRATCH)] + \
    RENDERED_STOPS + [RENDERED_SCRATCH, RENDERED_REPORT, RENDERED_TURN_CAP, r'LINUX GATE \(I8, PB1732', r'linux-gate\.sh']
# PB6357 item 1 (drift test): the implementer's instructions run NO whole-population gate. The spec template and the agent
# definition never tell an implementer to start `build-local`; only a PRED (a review-finding finisher re-gating a train) does.
NO_IMPLEMENTER_GATE = re.compile(r'build-local\.ps1|BUILD-LOCAL GATE|whole[- ]population gate step', re.IGNORECASE)

# kb/Work PB3701: a role's turn cap has ONE home, the `maxTurns` of `.claude/agents/<role>.md` (coord.agent_turn_cap), and
# every other statement of a cap is read from it or checked here. Each entry: (file, a regex whose one group is the
# number the file states, the roles whose cap that number is). A statement that vanished from its file is a failure too
# (the regex stopped matching, so the copy is no longer checked), and so is one that differs from the agent file.
CAP_COPIES = [
    ('.claude/skills/workstream/templates/MANDATORY-PRACTICES.md', r'implementer (\d+) \(raised from', ('cobol-implementer',)),
    ('.claude/skills/workstream/templates/MANDATORY-PRACTICES.md', r'read-only (\d+), implementer', ('cobol-adjudicator', 'cobol-refuter')),
    ('.claude/skills/workstream/templates/MANDATORY-PRACTICES.md', r'finisher transcript \(cap (\d+)\)', ('cobol-finisher',)),
    ('.claude/skills/workstream/templates/MANDATORY-PRACTICES.md', r'`cobol-implementer` \(Sonnet by default, Opus where routed \(P1\), medium, (\d+) turns\)', ('cobol-implementer',)),
    ('.claude/skills/workstream/templates/MANDATORY-PRACTICES.md', r'`cobol-finisher` \(Opus, medium, (\d+) turns', ('cobol-finisher',)),
    ('.claude/skills/workstream/references/cost-law-and-budget.md', r'\| implementer \| \*\*(\d+) turns\*\*', ('cobol-implementer',)),
    ('.claude/skills/workstream/references/cost-law-and-budget.md', r'read-only agent[^|]*\| \*\*(\d+) turns\*\*', ('cobol-adjudicator', 'cobol-refuter')),
    ('.claude/skills/workstream/SKILL.md', r'Turn caps: (\d+) for any read-only agent', ('cobol-adjudicator', 'cobol-refuter')),
    ('.claude/skills/workstream/SKILL.md', r'any read-only agent, (\d+) for an implementer', ('cobol-implementer',)),
    ('.claude/skills/workstream/templates/finisher-brief.md', r'Turn cap (\d+)\.', ('cobol-finisher',)),
]
# The implementer's spec TEMPLATE states NO number (it renders its `Turn cap {turn_cap}` line from the agent's maxTurns,
# kb/Work PB3701), so none can differ from the cap. The briefs that once held a second statement are folded into it (PB3777).
NUMBERLESS_CAP_BRIEFS = ('dispatch-spec-implementer.md',)
LITERAL_CAP = re.compile(r'\b\d{2,3}[- ]turns?\b|turn cap \d|cap of \d|hard cap:? \d|~\d{3}\b', re.IGNORECASE)
# kb/Work PB3741: the orchestrator's rules file also states no cap. Its prose quotes MEASURED turns ("about 147 turns"),
# which are data, so only a number written as the cap itself is refused ("the 220-turn cap", "a turn cap of 220", "cap of 220 turns").
NUMBERLESS_CAP_FILES = ('scripts/orchestrator/model_rules.json',)
TYPED_CAP = re.compile(r'\b\d{2,3}[- ]turn cap|turn cap (?:of )?\d|cap of \d{2,3} turns', re.IGNORECASE)


# P2: the blocking wait must RETURN when the verdict appears. `tail -f <log> | grep -m1 <verdict>` does not: grep exits
# on the match, but tail only notices at its next write, and the verdict is the log's LAST line, so the wait idles until
# its timeout (kb/Work PB1743, measured 2026-09-29: w72h's gate went green at 11:56 and its wait returned at 12:03:48,
# exit 124). The form is `until grep -q <verdict> <log>; do sleep 5; done`.
HANGING_WAIT = re.compile(r"tail -n \+1 -f[^\n]*grep -m1|tail -f[^\n]*grep -m1")


# kb/Work PB3777: the implementer's instruction file says each rule ONCE. Its two predecessors, a spec and a brief, carried the
# checkpoint protocol, the gate paragraph, the DEVLOG entry, I9, the citation rule and the STOP rule twice, and an implementer
# re-read all of it on every later turn. The template and every RENDERED spec (`msg-w<wave>-<letter>.txt`) are held to it:
# a sentence of once_rule.SENTENCE_MIN characters or more, whitespace collapsed, may not appear twice in one file. A sentence is two
# words or more: a lone token is a path the spec names in two roles, never a rule (kb/Work PB4005: a one-file group's root
# file ends both "THE GROUP IS ONE ROOT:" and "CODE SITES the notes name:", and waves 20261740, 20261751 and 20261755
# rendered RED on it).
NO_GATE_FILES = ('dispatch-spec-implementer.md', 'cobol-implementer.md')
ONCE_FILES = ('dispatch-spec-implementer.md', 'cobol-implementer.md')
RENDERED_SPEC_NAME = re.compile(r'msg-w[^-]+-[a-z0-9]+\.txt')
# A test-result file a brief or spec tells its agent to read (kb/Work PB4328 review R1-2): the gate writes exactly one
# `<assembly>.trx` per gated assembly in its run directory, so a name outside that set sends the agent to a file no gate
# writes (a golden lane looked for `leg-1-Conformance.trx` after the legs were deleted).
TRX_NAME = re.compile(r'[A-Za-z0-9_.-]+\.trx\b')
GATE_TRX = frozenset(f'{a}.trx' for a in GATED_ASSEMBLIES)


# kb/Work PB5764 (MANDATORY-PRACTICES P17, owner 2026-11-15): no instruction tells an agent to delete RECURSIVELY a path
# that holds a variable or a command substitution: `rd=$R/$id; rm -rf "$rd"` is `rm -rf /` when a variable is empty, and
# the harness warned the owner for every one the probing agents wrote. A brief, a template, a rendered spec and every
# instruction surface (the role definitions, the skills' and workflows' text, the loop units) is held to it; a line that
# cites the practice's note names the forms to forbid them and passes. A probe runs through scripts/orchestrator/run_probe.py.
_SPAN = r"[^\n;&|`]*"   # the rest of ONE command: a separator or a markdown code span's backquote ends it
VARIABLE_DELETE = re.compile(
    rf"(?<!git )\brm\s+(?:-[A-Za-z]*[rR][A-Za-z]*|--recursive)\b{_SPAN}\$"
    rf"|\b(?:rmdir|rd)\s+/s\b{_SPAN}[$%]"
    rf"|\b(?:Remove-Item|ri|del|rd|rmdir)\b(?:{_SPAN}-Recurse\b{_SPAN}\$|{_SPAN}\$[^\n;&|`]*-Recurse\b)"
    r"|\bshutil\.rmtree\(\s*(?![\s'\"])"
    rf"|\bgit\s+clean\b{_SPAN}\$", re.IGNORECASE)
VARIABLE_DELETE_RULE = 'PB5764'
VARIABLE_DELETE_SURFACES = ('.claude/agents/', '.claude/skills/', '.claude/workflows/', 'scripts/orchestrator/units/',
                            'CLAUDE.md', 'PROMPT.md')


def variable_deletes(rel, text):
    """The lines of `text` (the instruction file `rel`) that tell an agent to delete recursively a path that holds a
    variable (P17), as `rel:line: text` messages; a line citing VARIABLE_DELETE_RULE names the forms to forbid them."""
    return [f'{rel}:{n}: {line.strip()[:100]} (a recursive delete of a variable path, MANDATORY-PRACTICES P17, kb/Work '
            f'PB5764: run a probe through scripts/orchestrator/run_probe.py, remove a file by its literal path)'
            for n, line in enumerate(text.splitlines(), 1)
            if VARIABLE_DELETE.search(line) and VARIABLE_DELETE_RULE not in line]


def check(path, pats):
    text = path.read_text(encoding='utf-8')
    missing = [p for p in pats if not re.search(p if p != POINTER else re.escape(POINTER), text)]
    missing += variable_deletes(path.name, text)
    if path.name in ONCE_FILES or RENDERED_SPEC_NAME.fullmatch(path.name):
        missing += [f'PB3777: states twice: {s[:90]}…' for s in once_rule.repeated_sentences(text)]
    missing += [f'{n}: a test-result file no gate writes (the run directory holds {", ".join(sorted(GATE_TRX))})'
                for n in sorted(set(TRX_NAME.findall(text)) - GATE_TRX)]
    if path.name in NO_GATE_FILES and (m := NO_IMPLEMENTER_GATE.search(text)):
        missing.append(f'PB6357: {path.name} tells an implementer to run the whole-population gate ({m.group(0)!r}): the gate is a '
                       f'train\'s (train.py); an implementer runs targeted tests and cheap audits and reports READY')
    if HANGING_WAIT.search(text):
        missing.append('P2: a `tail -f … | grep -m1` wait (it idles to its timeout); use `until grep -q …; do sleep 5; done`')
    return missing


def turn_cap_copies(repo=None, agents_dir=None):
    """The statements of a role's turn cap that differ from the role's `maxTurns` (kb/Work PB3701), as messages: a copy
    in CAP_COPIES whose number differs or whose text is gone, an implementer brief that types a number, and a role
    whose agent file has no `maxTurns`."""
    repo = repo or REPO
    found = []
    for rel, rx, roles in CAP_COPIES:
        text = (repo / rel).read_text(encoding='utf-8')
        stated = re.findall(rx, text)
        if not stated:
            found.append(f'{rel}: no statement matching /{rx}/ (the cap it states is no longer checked)')
        for role in roles:
            cap = coord.agent_turn_cap(role, agents_dir)
            found += [f'{rel}: states {n} turns for {role}, whose maxTurns is {cap}' for n in stated if int(n) != cap]
    for name in NUMBERLESS_CAP_BRIEFS:
        text = (repo / '.claude' / 'skills' / 'workstream' / 'templates' / name).read_text(encoding='utf-8')
        found += [f'{name}: types a turn cap ({m.group(0)!r}); leave it to the `Turn cap {{turn_cap}}` placeholder' for m in LITERAL_CAP.finditer(text)]
    for rel in NUMBERLESS_CAP_FILES:
        text = (repo / rel).read_text(encoding='utf-8')
        found += [f'{rel}: types a turn cap ({m.group(0)!r}); point at coord.agent_turn_cap' for m in TYPED_CAP.finditer(text)]
    return found


# P1: a mechanical role takes its model from its own frontmatter (Sonnet). A per-call `model` on its agent() call
# OVERRIDES that, which is how "model: 'opus' on every agent" silently put clerks on Opus (owner 2026-09-27).
MECHANICAL = re.compile(r"agentType:\s*'cobol-(?:clerk|locator)'")
CALL_MODEL = re.compile(r"\bmodel:\s*'")


def mechanical_model_overrides():
    """Every workflow template line (or agent() option object) that names a mechanical role AND passes a model."""
    found = []
    for js in [*T.glob('*.js'), *(HERE.parents[1] / 'workflows').glob('*.js')]:
        for i, line in enumerate(js.read_text(encoding='utf-8').splitlines(), 1):
            if MECHANICAL.search(line) and CALL_MODEL.search(line):
                found.append(f'{js.name}:{i}')
    return found


# O2: NO TWO EDITORS OF ONE MEMBER (kb/Work PB4452, owner 2026-11-02: multiple editors of one file are allowed). Two
# groups of one wave are refused only when they edit the SAME MEMBER (inflight.hold: a member of one matches a member of
# the other on a file both claim, from the groups file's `file_set` and `member_set`), `after:` or not. A shared file,
# a file either claims whole, or a shared Markdown section (source_units.is_prose, kb/Work PB6517) never refuses a pair: git's three-way merge combines their branches, and a finisher
# repairs a real conflict. The planner still fuses one file family into ONE group while one implementer can hold it
# (kb/Work PB4396, plan_wave.plan_partition); past that, the rest is a second group of the same wave, side by side.
PRIMARY = re.compile(r'src/[\w./-]+\.(?:cs|g4)')


def group_claim(g):
    """A group's claim as the groups file states it: its `file_set` with its `member_set` (plan_wave.py writes both), or,
    for a hand-built group without one, the primary src/ file its `root` names, whole."""
    files = g.get('file_set') or ([m.group(0)] if (m := PRIMARY.search(g.get('root', ''))) else [])
    return inflight.Claim.of(files, g.get('member_set'))


def claims_meet(groups_path):
    """Every pair of groups in the groups file that edit the same member, as `A+B on <file#member>` (O2, inflight.hold,
    kb/Work PB4452): a shared file alone never makes a pair. No `after:` excuses one."""
    groups = json.loads(groups_path.read_text(encoding='utf-8'))['groups']
    found = []
    for i, a in enumerate(groups):
        for b in groups[i + 1:]:
            if hit := inflight.hold(group_claim(a), group_claim(b)):
                found.append(f"{a['letter']}+{b['letter']} on {hit}")
    return found


def specs_missing_requirements(groups_path, specs):
    """The (spec name, requirement) pairs where a rendered spec lacks a requirement the groups file declares (kb/Work
    PB3359). A group's `requirements` is {campaign lead: [requirement]}, the lead notes' `## Standing requirements`
    (groups.group_requirements) of every campaign the group's notes belong to: the owner's instructions that the
    group must meet, which reach an implementer only through its spec. A spec is matched to its group by the name
    `msg-w<wave>-<letter>.txt` (make_dispatch_specs.py's), so a group's requirement is checked in its OWN spec only.
    Whitespace is compared collapsed, as the planner collapses it. A group with none declares none."""
    doc = json.loads(groups_path.read_text(encoding='utf-8'))
    found = []
    for s in specs:
        path = pathlib.Path(s)
        text = ' '.join(path.read_text(encoding='utf-8').split()) if path.exists() else ''
        m = re.fullmatch(r'msg-w[^-]+-([a-z0-9]+)\.txt', path.name)
        for g in doc.get('groups', []):
            if m and g.get('letter', '').lower() != m.group(1):
                continue
            for reqs in (g.get('requirements') or {}).values():
                found += [(path.name, r) for r in reqs if ' '.join(r.split()) not in text]
    return found


def specs_with_wrong_linux_gate(groups_path, specs):
    """The rendered spec names whose LINUX GATE paragraph is not the one their group's file set calls for (kb/Work
    PB3381, MANDATORY-PRACTICES I8): a host-I-O group (make_dispatch_specs.host_io over its `file_set`) runs CI's Linux
    legs at its own gate, every other group leaves them to the landing. Matched by name like
    specs_missing_requirements; a group whose groups file carries no `file_set` was decided by the renderer from its
    notes' declared set, which this check does not recompute (the planner's self-test pins that arm)."""
    import make_dispatch_specs as mds  # noqa: PLC0415  (the one HOST_IO and the one paragraph text)
    doc = json.loads(groups_path.read_text(encoding='utf-8'))
    found = []
    for s in specs:
        path = pathlib.Path(s)
        m = re.fullmatch(r'msg-w[^-]+-([a-z0-9]+)\.txt', path.name)
        g = next((g for g in doc.get('groups', []) if m and g.get('letter', '').lower() == m.group(1)), None)
        if g is None or not (isinstance(g.get('file_set'), list) and g['file_set']) or not path.exists():
            continue
        if mds.LINUX_GATE[mds.host_io(g['file_set'])] not in path.read_text(encoding='utf-8'):
            found.append(f"{path.name} ({'a host-I-O group' if mds.host_io(g['file_set']) else 'no host-I-O file'})")
    return found


# PB1699: the generic fleet scripts and base skills are CONSUMED from the pinned public submodule, never copied or
# wrapped. Four ways that silently rots: the pin moves and the overlays still name the old version; `.agent-fleet.json`
# carries a key no script accepts (it would be ignored); a brief names a submodule script that is not there; or a
# caller still points at the retired project copies.
REPO = HERE.parents[2]
SKILLS = REPO / 'tools' / 'claude-skills'
OVERLAYS = ['workstream', 'gate', 'review', 'spec-lookup']
PIN = re.compile(r'brent-tools (\d+\.\d+\.\d+)')
RETIRED = re.compile(r'scripts/spec/(?:orient|fix_clusters|status_delta)\.py')
SUBMODULE_SCRIPT = re.compile(r'tools/claude-skills/([\w./-]+\.(?:py|js))')
FROZEN = ('DEVLOG/', 'docs/rearchitecture/evidence/')

# kb/Work PB3780: the workstream overlay is loaded by EVERY loop unit (about 45 turns each), so it must not order the load of
# its base skill (agent-fleet, 4.5K tokens re-read on each turn for text the overlay states again in project terms), it
# stays under SKILL_MAX_BYTES, and every reference file it sends a reader to exists: the base's by its full submodule path,
# its own by `references/<file>.md` in the skill's directory. The other overlays (gate, review, spec-lookup) are loaded for
# one job each and still invoke their base first.
BASE_ON_DEMAND = ('workstream',)
SKILL_MAX_BYTES = 15_000
ORDERS_BASE_LOAD = re.compile(r'Invoke `brent-tools:[\w-]+` \(Skill tool\)|Read `tools/claude-skills/skills/[\w-]+/SKILL\.md`')
REFERENCE_FILE = re.compile(r'(tools/claude-skills/skills/[\w-]+/)?references/([\w.-]+\.md)')


def overlay_problems(name, text, repo=None):
    """What is wrong with the overlay `name`'s SKILL.md `text` (kb/Work PB1699, PB3780), as messages: a base-on-demand overlay
    that orders its base's load, is larger than SKILL_MAX_BYTES or names a reference file that does not exist; any other
    overlay that names no brent-tools base skill."""
    repo = repo or REPO
    if name not in BASE_ON_DEMAND:
        return [] if 'brent-tools:' in text else [f'{name} overlay does not invoke its brent-tools base skill first']
    found = []
    if ORDERS_BASE_LOAD.search(text):
        found.append(f'{name} overlay orders its base skill\'s load (kb/Work PB3780: read the base reference the job needs, once)')
    if len(text.encode('utf-8')) > SKILL_MAX_BYTES:
        found.append(f'{name} SKILL.md is {len(text.encode("utf-8"))} bytes, over {SKILL_MAX_BYTES} (kb/Work PB3780: '
                     f'move narrative to references/)')
    for base, file in sorted(set(REFERENCE_FILE.findall(text))):
        where = repo / base / 'references' if base else repo / '.claude' / 'skills' / name / 'references'
        if not (where / file).is_file():
            found.append(f'{name} SKILL.md names {(base or "") + "references/" + file}, which does not exist')
    return found


# kb/Work PB4334 (owner decision 1 of PB4323, kb/Work PB4328): the gate runs the WHOLE population, so the words of the
# gating it retired (batched gating, a plan's legs and tiers, the impact map) must not instruct anyone. They belong to the
# surfaces an agent or an author is TOLD what to do by; a line may name them only as history, citing PB4328 (the landing that
# retired them), and "no impact map" is the statement of the retirement itself.
RETIRED_GATING = re.compile(r'\btier 0[a-d]\b|LEG 1 ONLY|batched gating|(?<!no )impact map|\bleg 1\b', re.IGNORECASE)
GATING_SURFACES = ('.github/', '.claude/', 'CLAUDE.md')
GATING_HISTORY = 'PB4328'


def retired_gating_lines(rel, text):
    """The lines of the instruction surface `rel` that instruct in the words of the retired gating, as `rel:line: text`
    messages: a line is history, and passes, when it cites PB4328. This module names the words, so it is no surface."""
    if not rel.startswith(GATING_SURFACES) or rel == '.claude/skills/workstream/check_practices.py':
        return []
    return [f'{rel}:{n}: {line.strip()[:100]} (the gate runs the whole population, kb/Work PB4328; name the retired gating '
            f'only as history, citing PB4328)'
            for n, line in enumerate(text.splitlines(), 1)
            if RETIRED_GATING.search(line) and GATING_HISTORY not in line]


# kb/Work PB6580: the rolling wave reviews nothing; the loop's review lane is the one runner of every branch review and
# its findings finishers. An instruction surface that still tells an agent a wave reviewer, its `reviewScratch` directory
# or a wave review finisher runs describes a step that does not (review R1-2 of train-20261201T114437Z); a line that cites
# PB6580 is history and passes.
RETIRED_WAVE_REVIEW = re.compile(r"reviewScratch|wave'?s? review finisher|wave reviewer|rolling wave dispatches you",
                                 re.IGNORECASE)
WAVE_REVIEW_SURFACES = ('.claude/',)
WAVE_REVIEW_HISTORY = 'PB6580'


def retired_wave_review_lines(rel, text):
    """The lines of the instruction surface `rel` that describe the retired in-wave review as running, as `rel:line: text`
    messages: a line citing PB6580 is history and passes. This module names the words, so it is no surface."""
    if not rel.startswith(WAVE_REVIEW_SURFACES) or rel == '.claude/skills/workstream/check_practices.py':
        return []
    return [f'{rel}:{n}: {line.strip()[:100]} (the review lane runs every branch review, kb/Work PB6580; name the in-wave '
            f'review only as history, citing PB6580)'
            for n, line in enumerate(text.splitlines(), 1)
            if RETIRED_WAVE_REVIEW.search(line) and WAVE_REVIEW_HISTORY not in line]


# kb/Work PB4466 (MANDATORY-PRACTICES P16): an agent's files go in ITS OWN scratch directory, never the harness's session
# scratchpad, the one folder every agent of a session shares (two agents' `callers.py` collided there in wave 20261834, and one
# ran the other's copy against its own worktree). The surfaces an agent is told what to do by may name the scratchpad only
# as "the session scratchpad", the folder they forbid; any other mention is an instruction to write there.
SCRATCHPAD_SURFACES = ('.claude/', 'scripts/hooks/')
# The two files that exist to NAME the folder: this check and the hook that refuses a call naming it (kb/Work PB4473).
SCRATCHPAD_NAMERS = ('.claude/skills/workstream/check_practices.py', 'scripts/hooks/own_scratch.py')
BARE_SCRATCHPAD = re.compile(r'(?<!session )scratchpad', re.IGNORECASE)


def bare_scratchpad_lines(rel, text):
    """The lines of the instruction surface `rel` that name the scratchpad other than as "the session scratchpad", as
    `rel:line: text` messages. This module names the word, and `.claude/settings*.json` holds permission paths, so neither is a
    surface; a hook's self-test may quote the message it pins."""
    if not rel.startswith(SCRATCHPAD_SURFACES) or rel in SCRATCHPAD_NAMERS \
            or rel.startswith('.claude/settings') or re.search(r'(?:^|/)test_[^/]*\.py$', rel):
        return []
    return [f'{rel}:{n}: {line.strip()[:100]} (an agent writes under its own scratch directory, MANDATORY-PRACTICES P16, '
            f'kb/Work PB4466; name the shared folder only as "the session scratchpad")'
            for n, line in enumerate(text.splitlines(), 1) if BARE_SCRATCHPAD.search(line)]


def fleet_tooling():
    plugin = SKILLS / '.claude-plugin' / 'plugin.json'
    if not plugin.exists():
        return ['tools/claude-skills is not checked out — run: git submodule update --init tools/claude-skills']
    found = []
    version = json.loads(plugin.read_text(encoding='utf-8'))['version']
    for name, path in [(o, REPO / '.claude' / 'skills' / o / 'SKILL.md') for o in OVERLAYS] + \
                      [('PB1699', REPO / 'kb' / 'Work' / 'PB1699.md')]:
        pins = set(PIN.findall(path.read_text(encoding='utf-8')))
        if pins != {version}:
            found.append(f'{name} names brent-tools {sorted(pins) or "no version"}, the submodule is {version}')
        if name in OVERLAYS:
            found += overlay_problems(name, path.read_text(encoding='utf-8'))
    sys.path.insert(0, str(SKILLS / 'skills' / 'agent-fleet' / 'references'))
    try:
        import fleet_config
        _, cfg = fleet_config.load(REPO / fleet_config.NAME)
        sources = ''.join((SKILLS / 'skills' / 'agent-fleet' / 'references' / s).read_text(encoding='utf-8')
                          for s in ('orient.py', 'fix_clusters.py', 'status_delta.py'))
        found += [f'.agent-fleet.json key {k!r} is no flag of the fleet scripts' for k in cfg
                  if f'"--{k.replace("_", "-")}"' not in sources]
    except (OSError, ValueError, ImportError) as e:
        found.append(f'.agent-fleet.json: {e}')
    tracked = subprocess.run(['git', 'ls-files', '-z'], cwd=REPO, capture_output=True, text=True,
                             encoding='utf-8').stdout.split('\0')
    for rel in tracked:
        if not rel or rel.startswith(FROZEN) or rel.startswith('tools/claude-skills') or \
                not rel.endswith(('.md', '.py', '.js', '.ps1', '.sh', '.yml', '.json', '.txt')):
            continue
        try:
            text = (REPO / rel).read_text(encoding='utf-8')
        except (OSError, UnicodeDecodeError):
            continue
        found += retired_gating_lines(rel, text)
        found += bare_scratchpad_lines(rel, text)
        found += retired_wave_review_lines(rel, text)
        if rel.startswith(VARIABLE_DELETE_SURFACES) and rel.endswith(('.md', '.js')):
            found += variable_deletes(rel, text)
        if RETIRED.search(text):
            found.append(f'{rel} still calls a retired project copy (use the tools/claude-skills path)')
        found += [f'{rel} names tools/claude-skills/{m}, which the pinned submodule does not have'
                  for m in sorted(set(SUBMODULE_SCRIPT.findall(text))) if not (SKILLS / m).exists()]
    return found


def main():
    bad = 0
    tooling = fleet_tooling()
    if tooling:
        bad += 1
        print('FAIL     fleet tooling (kb/Work/PB1699):\n' + '\n'.join(f'           {t}' for t in tooling))
    else:
        print('ok       fleet tooling: pin, overlays, .agent-fleet.json, submodule script paths, no retired copies')
    over = mechanical_model_overrides()
    if over:
        bad += 1
        print(f'FAIL     mechanical role given a per-call model (P1 — it overrides its Sonnet frontmatter): {over}')
    caps = turn_cap_copies()
    if caps:
        bad += 1
        print('FAIL     a turn cap differs from its role\'s maxTurns (kb/Work PB3701, P5):\n' + '\n'.join(f'           {c}' for c in caps))
    else:
        print('ok       turn caps: every statement matches its role\'s maxTurns; the implementer spec template types no number')
    groups_files = [pathlib.Path(a) for a in sys.argv[1:] if a.endswith('.json')]
    for gp in groups_files:
        cfg = json.loads(gp.read_text(encoding='utf-8'))
        # the fleet paths' one rule (coord.fleet_stop_problem, scratch_problem: kb/Work PB2483, PB3114), the same the
        # planner and the spec renderer ask before they write
        for why in (coord.fleet_stop_problem(cfg.get('stop_file') or ''), coord.scratch_problem(cfg.get('scratch') or '')):
            if why:
                bad += 1
                print(f'FAIL     {gp.name}: {why} (P3)')
        clash = claims_meet(gp)
        if clash:
            bad += 1
            print(f'FAIL     {gp.name}: groups that edit the same member: same-member work is ONE group (its overflow for what '
                  f'one implementer cannot hold); a shared file alone never refuses a pair (O2, kb/Work PB4452): {clash}')
        else:
            print(f'ok       {gp.name}')
    specs = [a for a in sys.argv[1:] if not a.endswith('.json')]
    for gp in groups_files:
        lacking = specs_missing_requirements(gp, specs)
        if lacking:
            bad += 1
            print(f'FAIL     {gp.name}: standing campaign requirements missing from rendered specs (kb/Work PB3359): '
                  + '; '.join(f'{n}: {r[:80]}' for n, r in lacking))
        wrong = specs_with_wrong_linux_gate(gp, specs)
        if wrong:
            bad += 1
            print(f'FAIL     {gp.name}: the LINUX GATE paragraph is not the group\'s (host-I-O groups run the Linux legs '
                  f'at their gate, kb/Work PB3381): {"; ".join(wrong)}')
    if len(sys.argv) > 1:
        targets = [(pathlib.Path(a), SPEC) for a in specs]
    else:
        targets = [(AGENTS / f if f == 'cobol-implementer.md' else T / f, pats) for f, pats in BRIEFS.items()] \
            + [(REPO / f, pats) for f, pats in CODE_PROMPTS.items()]
    for path, pats in targets:
        if not path.exists():
            print(f'MISSING  {path}'); bad += 1; continue
        miss = check(path, pats)
        if miss:
            bad += 1
            print(f'FAIL     {path.name}: missing {miss}')
        else:
            print(f'ok       {path.name}')
    print('=== PRACTICES CHECK: ' + ('GREEN' if not bad else f'RED ({bad})') + ' ===')
    return 1 if bad else 0


if __name__ == '__main__':
    ensure_utf8()
    sys.exit(main())
