export const meta = {
  name: 'rolling-wave',
  description: 'Rolling fix lane: a queue of implementer groups run N at a time (a freed slot is refilled at once); each READY or DONE return is handed to the loop\'s landing driver, which gates, reviews and lands it (kb/Work PB6580); the wave reviews and lands nothing',
  whenToUse: 'The standard fix-lane dispatch (workstream references/rolling-wave.md and landing.md): fill a freed slot the moment it frees; wake the landing driver on each READY or DONE return (landing_driver.py wake, kb/Work PB6580), whose lanes take the branch to main.',
  phases: [
    { title: 'Implement', detail: 'cobol-implementer per group, isolated worktrees, rolling pool; a gate finisher for a handed gate that is not GREEN; the landing driver woken per READY or DONE return' },
  ],
}

// args: { scratch, wave, stop_file, global_stop, concurrency (plan_wave.py wave_concurrency: the gate pool's cap in force, at least 1; kb/Work PB5303), groups: [{letter, lead, notes, codes}],
//         gate_fix_rounds (1), gate_await_wait_s (540), gate_await_windows (one per 9 minutes of the ceiling) }
// THE WAVE STARTS NO LANDER AND NO REVIEWER (kb/Work PB3023, PB6580; DESIGN-orchestrator-loop.md section 4.9): it produces
// READY and DONE branches and hands each to the loop's landing driver as it comes back (THE HAND-OFF below), whose lanes
// gate, review and land it (`scripts/orchestrator/enqueue.py land`: main merged in, the DEVLOG stamp, the landing checks,
// one pull request into GitHub's merge queue).
// Specs are pre-rendered by make_dispatch_specs.py as <scratch>\msg-w<wave>-<letter>.txt.
const S = args.scratch
const W = args.wave
// GRACEFUL STOP IS SCOPED (MANDATORY-PRACTICES P3, kb/Work PB2483): every agent obeys this fleet's own stop file
// (args.stop_file, <scratch>\STOP-<scope>) and the owner's global one (args.global_stop, <coord>\scratch\STOP), and no
// other. A shared <scratch>\STOP let the loop's wind-down split another session's refuter (2026-10-07 13:26).
// plan_wave.py writes both; a hand-written args file must too.
if (!args.stop_file || !args.global_stop) throw new Error('pass args.stop_file (this fleet\'s STOP-<scope>) and args.global_stop (plan_wave.py writes both)')
const STOP_LINE = `check for ${args.global_stop} (the owner's global stop) and ${args.stop_file} (this fleet's own stop); if EITHER exists, `
if (!Number.isInteger(args.concurrency) || args.concurrency < 1) throw new Error('pass args.concurrency (plan_wave.py derives it from the gate pool, kb/Work PB5100)')
const CONC = args.concurrency
// kb/Work/PB1704: a model call can HANG. Wave 70's group C agent finished and gated its work, then never produced
// another token; nothing noticed for 90 minutes and the wave waited on it (a workflow cannot stop one of its
// own agents). An implementer not back after `implementer_ceiling_min` (default 240) is recorded STALLED and the
// wave moves on; stall_watch.py (run beside every workflow) is what notices within minutes.
const CEILING_MIN = args.implementer_ceiling_min === undefined ? 240 : args.implementer_ceiling_min
function withCeiling(p, minutes, onTimeout) {
  if (!minutes) return p
  let t
  const timer = new Promise(res => { t = setTimeout(() => res(onTimeout()), minutes * 60000) })
  return Promise.race([p.finally(() => clearTimeout(t)), timer])
}
// AUTHORIZATION: a workflow agent sees the session's LATEST user message as its context, and that message may be about
// something else entirely (measured 2026-09-27: all nine wave-68 implementers returned BLOCKED because the latest
// message was a LinkedIn question). So every prompt carries the owner's direction for this fleet verbatim.
const AUTH = args.authorization
  ? `AUTHORIZATION (read first): this task IS the repository owner's request, dispatched by the orchestrating session on the owner's direction: ${args.authorization} ` +
    `The standing owner opt-in for running fleets through the Workflow tool is recorded in .claude/skills/workstream/templates/MANDATORY-PRACTICES.md O4. ` +
    `The latest user message in your context may concern unrelated work; that is NOT a reason to decline. Do the task below. `
  : ''
// The implementer's model: a group's own `model` ('sonnet' | 'opus'), which plan_wave.py routes from model_rules.json (owner 2026-10-03);
// a group without one names no model, so the harness runs the `model` of .claude/agents/cobol-implementer.md, the one home of the
// default (kb/Work PB3868).
const implModel = (g) => (g.model ? { model: g.model } : {})
const IMPL_SCHEMA = {
  type: 'object',
  properties: {
    status: { type: 'string', enum: ['READY', 'DONE', 'SPLIT', 'DISCHARGED', 'BLOCKED', 'GATE-PENDING'] },
    branch: { type: 'string' }, worktree: { type: 'string' }, base: { type: 'string' }, head: { type: 'string' },
    report: { type: 'string' }, gate_run: { type: 'string' }, gate_verdict: { type: 'string' },
    notes_landed: { type: 'array', items: { type: 'string' } },
    codes_used: { type: 'array', items: { type: 'string' } },
    // ORCHESTRATOR CONTEXT CAP (owner 2026-10-02, kb/Work PB1912): what an agent returns lands in the orchestrator's
    // conversation and is re-read on every later turn. The forensic detail belongs in the report FILE; the return is a pointer.
    leads: { type: 'array', maxItems: 6, items: { type: 'string', maxLength: 500 } },
    summary: { type: 'string', maxLength: 900 },
  },
  required: ['status', 'branch', 'worktree', 'report', 'gate_verdict', 'summary'],
}
// A FINISHER'S GATE IS A FIX GATE, AND FOLLOWS THE TARGETED TESTS (MANDATORY-PRACTICES I12; owner 2026-11-07 through Mythos, kb/Work PB4888).
// Wave 20261887's fix cycles were 86 % gate time (22 gates, 11 RED): the finisher runs the tests that cover what it changed before it
// spends a slot, and its re-gate (a branch one fix away from CLEAN) is served before an implementer's first gate (gate_slot.py GATE_CLASSES).
const FIX_GATE_LINE =
  `BEFORE YOU GATE (MANDATORY-PRACTICES I12, kb/Work PB4888): when you changed code or a test, run \`dotnet test --filter\` (P12's filter rules) over the tests that cover what each finding touched, the finding's own golden or test and the tests of the members you changed, and launch the gate only once they pass (the gate stays the only evidence; this only stops a known RED from spending a slot and a whole run). ` +
  `Launch the gate as a FIX gate: \`$env:COBOL_GATE_CLASS = 'fix'\` in the PowerShell that starts \`pwsh scripts/build-local.ps1 -Priority BelowNormal\` (gate_slot.py serves a fix gate before an implementer's, so this branch does not queue behind a new group's first gate). `
const RETURN_LINE =
  `⛔ YOUR LAST ACTION MUST BE THE StructuredOutput CALL — never end on a report file or a summary message (three agents in waves 65-67 did, and their finished branches were stranded): ` +
  `status, your ACTUAL branch (git branch --show-current), your worktree path, base sha, head sha, report path, your last gate's run directory (TestResults/build-local/<run>, whose verdict.json records its timings) and its verdict line, the notes you landed, the codes you used, and any new leads (text; do NOT allocate PB ids). ` +
  `⛔ KEEP THE RETURN SHORT: summary at most 900 characters, at most 6 leads of at most 500 characters each (each lead: repro path and code site), and every detail goes in your report file, which the orchestrator reads only on demand. ` +
  `GATE-PENDING is for ONE case only (kb/Work PB3536; MANDATORY-PRACTICES P2): you reach your turn cap while your own gate still runs — then checkpoint-commit, write STATUS.md and your report (header \`Status: GATE-PENDING\` and \`Gate run: <the run directory>\`), and return status GATE-PENDING with that run directory as gate_run and your head; the wave awaits the gate's verdict for you.`

// A GATE HANDED TO THE WAVE (kb/Work PB3536; owner 2026-10-22 ~16:50 PDT: "Reruning these simply wastes tokens: but the
// workflow returned before its gate finished, so it needs the gate re-run at its head and a round-2 review. - we
// should have the failure in the first place"). An agent that reaches its turn cap while its gate runs returns
// GATE-PENDING with the gate's run directory: the gate runs DETACHED (scripts/gate.py starts it through
// scripts/detached.py), so the agent's return does not kill it, and its verdict lands in the run directory's verdict
// file. The wave AWAITS that file, inside the same ceiling, one window at a time: ONE mechanical cobol-locator per
// window runs `gate.py --await <run> --worktree <its worktree>` (a workflow script has no process API; a
// relative run name is the agent's WORKTREE's run, never the main checkout's: gate_runs.resolve_run) and returns
// its exit code and line. Exit 0 (GREEN) continues exactly as a DONE return carrying that verdict, handed to the landing
// driver (the survey's finished test reads the report: `Status: GATE-PENDING` is finished only when its gate run is GREEN
// at its HEAD, reports.Report.finished). Any other verdict (RED; NOT RUN, a process that DIED among them;
// BUSY, a gate that never ran) goes to a GATE FINISHER, at most `gate_fix_rounds`. No verdict by
// the last window, or the ceiling, is STALLED. Before PB3536 the wave read any non-DONE as SPLIT and the next wave's
// finisher re-ran the same gate at the same head (wave 1150 group A's review finisher, whose gate the return killed).
const GATE_FIX_ROUNDS = args.gate_fix_rounds === undefined ? 1 : args.gate_fix_rounds
const AWAIT_WAIT_S = args.gate_await_wait_s === undefined ? 540 : args.gate_await_wait_s
const AWAIT_WINDOWS = args.gate_await_windows === undefined ? Math.max(1, Math.ceil((CEILING_MIN || 240) / 9)) : args.gate_await_windows
// `--await`'s exit while the gate still runs: gate_runs.AWAIT_PENDING_EXIT (3 is BUSY there, kb/Work PB3527);
// test_rolling_wave.py holds the two equal.
const AWAIT_PENDING_EXIT = 4
const AWAIT_SCHEMA = {
  type: 'object',
  properties: { exit: { type: 'integer' }, line: { type: 'string', maxLength: 1200 } },
  required: ['exit', 'line'],
}
async function awaitGate(g, r, label, ctl) {
  for (let w = 1; w <= AWAIT_WINDOWS && !ctl.cancelled; w++) {
    let v = null
    try {
      v = await agent(
        AUTH + `Run exactly ONE command, from the repository root E:\\COBOL, with the Bash tool's timeout set to 600000 ms, and nothing else: ` +
        `python scripts/gate.py --await "${r.gate_run}" --worktree "${r.worktree}" --wait-s ${AWAIT_WAIT_S} ` +
        `— then call StructuredOutput with its exit code as \`exit\` and its last line verbatim as \`line\`. ` +
        `Read no file, judge nothing, retry nothing: an exit code other than 0 is an answer, not an error.`,
        { label: `gate-await-${label}-${w}`, phase: 'Implement', agentType: 'cobol-locator', schema: AWAIT_SCHEMA })
    } catch (e) { v = null }
    if (v && v.exit !== AWAIT_PENDING_EXIT) return v
  }
  return null
}

function fixGate(g, r, v, round) {
  return agent(
    AUTH + `You are the wave-${W} GATE FINISHER for group ${g.letter} (${g.notes}), gate round ${round} (kb/Work PB3536). ` +
    `Your dispatch spec is the file ${S}\\msg-w${W}-${g.letter.toLowerCase()}.txt — read it WHOLE and follow its brief, codes, gate, checkpoint and stop rules; its notes are implemented on the branch. ` +
    `FIRST \`git merge ${r.branch}\` into your branch (head ${r.head}; worktree ${r.worktree}), then run \`python tools/claude-skills/skills/agent-fleet/references/status_delta.py ${r.worktree}\` and read ${r.report} as your orientation. ` +
    `Its gate (run ${r.gate_run}) ended: ${v.line} — read that run's verdict.json, its gate.log and each assembly's \`<assembly>.log\` and \`<assembly>.trx\`, and fix every red at its root with the sibling sweep (a gate that DIED or was NOT RUN with no red of the change needs only the re-gate). ` +
    FIX_GATE_LINE + `Re-gate (the spec's gate, blocking on its verdict line). Then REWRITE the report at ${r.report} for YOUR branch: its header names your worktree, branch, base and HEAD and your status, and its gate section your verdict. ` +
    `Before EACH new step ${STOP_LINE}checkpoint-commit, write STATUS.md NEXT and the report, and return status SPLIT. ` +
    RETURN_LINE,
    { label: `gatefix-${g.letter}-r${round}`, phase: 'Implement', agentType: 'cobol-implementer', isolation: 'worktree', schema: IMPL_SCHEMA, ...implModel(g) }
  ).then(f => f ? { ...f, letter: g.letter, lead: g.lead, notes: g.notes, codes: g.codes } : { ...r, status: 'NO-RESULT', finisher: 'NO-RESULT' })
}

// A return as the rest of the wave reads it once any gate it handed over has settled: GATE-PENDING whose gate is
// GREEN reads DONE (the survey's finished test still decides), RED goes to a gate finisher (whose own return settles the same
// way), no verdict is STALLED. Every other return passes through unchanged.
async function settleGate(g, r, label, ctl, round = 1) {
  if (!r || r.status !== 'GATE-PENDING') return r
  if (!r.gate_run) {
    log(`${g.letter}: ${label} returned GATE-PENDING with no gate run directory; read as SPLIT`)
    return { ...r, claimed: r.status, status: 'SPLIT' }
  }
  const v = await awaitGate(g, r, label, ctl)
  if (!v) {
    log(`${g.letter}: ${label}'s gate ${r.gate_run} wrote no verdict within the ceiling; recorded STALLED (kb/Work PB3536)`)
    return { ...r, claimed: r.status, status: 'STALLED', gate_verdict: `no verdict in ${r.gate_run}` }
  }
  log(`${g.letter}: ${label}'s handed gate ${r.gate_run}: exit ${v.exit}`)
  if (v.exit === 0) return { ...r, claimed: r.status, status: 'DONE', gate_verdict: v.line, gate_awaited: true }
  if (round > GATE_FIX_ROUNDS || ctl.cancelled) {
    log(`${g.letter}: ${label}'s gate is not GREEN and the gate finisher rounds (${GATE_FIX_ROUNDS}) are spent; read as SPLIT`)
    return { ...r, claimed: r.status, status: 'SPLIT', gate_verdict: v.line }
  }
  let f = null
  try { f = await fixGate(g, r, v, round) } catch (e) { f = null }
  if (!f) return { ...r, claimed: r.status, status: 'SPLIT', gate_verdict: v.line, finisher: 'NO-RESULT' }
  return settleGate(g, f, `gate finisher round ${round}`, ctl, round + 1)
}

// THE HAND-OFF TO THE LANDING DRIVER (kb/Work PB6580, decided in PB6579; owner 2026-11-30: "Each path to main should run
// sequentially, not wait indefinate time for some random other process to detect its waiting and pick it up"). The wave
// implements; it reviews nothing. A READY branch is the train's (train.py: one gate, one review, one landing, kb/Work
// PB6357), and a DONE branch (its own gate GREEN: a re-gate a pred asked for, or a handed gate the wave awaited) is the review
// lane's; both lanes run only inside the loop's ONE landing driver (scripts/orchestrator/landing_driver.py), whose cycle takes
// each path from READY or DONE to merged, each step started when the one before ends: the gate, the release, the ONE
// reviewer, the ONE findings finisher and its re-review, the landing, the merge watch. So the moment an implementer
// returns READY, DONE or DISCHARGED, ONE mechanical cobol-locator runs `landing_driver.py wake` (a workflow script has no
// process API), and the driver's next cycle starts within its poll, not after the rest of its idle wait. Until PB6580 the
// wave reviewed a DONE branch in its own slot and answered FINDINGS with its own review finishers (kb/Work PB3027,
// PB3381): a second runner of the same steps, whose findings the review lane then had to wait for (its report grace, the
// wave lease) and whose rounds the planner had to tell from the lane's.
// Whether the returned report is FINISHED is the survey's one predicate (reports.Report.finished, prune_worktrees.py),
// which the driver's lanes read: the wave no longer asks it.
const WAKE_SCHEMA = {
  type: 'object',
  properties: { exit: { type: 'integer' }, line: { type: 'string', maxLength: 400 } },
  required: ['exit', 'line'],
}
const HANDED = ['READY', 'DONE', 'DISCHARGED']

async function handOff(g, r) {
  if (!r || !HANDED.includes(r.status)) return r
  const why = `w${W} ${g.letter} ${r.status} ${r.branch || '(no branch named)'}`
  let v = null
  try {
    v = await agent(
      AUTH + `Run exactly ONE command, from the repository root E:\\COBOL, and nothing else: ` +
      `python scripts/orchestrator/landing_driver.py wake --why "${why}" ` +
      `— then call StructuredOutput with its exit code as \`exit\` and its last line verbatim as \`line\`. ` +
      `Read no file, judge nothing, retry nothing: an exit code other than 0 is an answer, not an error.`,
      { label: `wake-${g.letter}`, phase: 'Implement', agentType: 'cobol-locator', schema: WAKE_SCHEMA })
  } catch (e) { v = null }
  // a wake that did not run costs time, never the path: the driver's own cycle reads the branch within its idle wait
  log(`${g.letter}: ${r.status} ${r.branch || ''} handed to the landing driver: ` +
      (v ? `exit ${v.exit}: ${v.line}` : 'the wake gave no answer; the driver reads it at its next cycle'))
  return { ...r, handed: v ? v.exit === 0 : false }
}

// SAME-FILE SUCCESSORS (kb/Work PB3381; owner 2026-10-18: "We should not be holding finished work this long,
// continually postponing it. Something in our process is flawed", and "Make the changes now and land the clean links as
// they come."): a group with `after: '<letter>'` starts once that predecessor's result is in. It is told the
// predecessor's branch, head and report, merges THAT branch, and orients from that report's "For the next implementer"
// section instead of re-surveying the file (owner 2026-09-27: fix related work together and minimize repetitive context
// gathering). NOTHING IS HELD: the predecessor's path is the landing driver's from its return, and the survey's own rules
// decide the two branches' order (prune_worktrees.py `contained`: a branch whose tip the successor contains and that
// carries no clean stamp lands through the successor; `carrying_findings`: a successor carrying the predecessor's
// unanswered review findings waits for them).
const queue = [...args.groups]
const results = []
const byLetter = {}        // letter -> the group's result, as its successor reads it
const staged = []          // READY (kb/Work PB6357): targeted tests green; the driver's train gates, reviews and lands it
const handed = []          // DONE or DISCHARGED: the driver's review lane reviews it and its landing lane lands it
let running = 0
let wake = () => {}

function successorNote(g) {
  if (!g.after) return ''
  const p = byLetter[g.after]
  if (!p || !(p.head && p.head !== p.base)) {
    return `Your predecessor group ${g.after} produced NO branch (status ${p ? p.status : 'never ran'}); start from main as usual. `
  }
  return `⛔ SAME-FILE SUCCESSOR: your predecessor group ${g.after} (${p.notes}) ended ${p.status} on its branch ${p.branch} ` +
    `(worktree ${p.worktree}, head ${p.head}, report ${p.report}). ` +
    `FIRST \`git merge ${p.branch}\` (head ${p.head}) into your branch, then read that ` +
    `report's "For the next implementer" section and its STATUS.md as your orientation for the shared file — run ` +
    `\`python tools/claude-skills/skills/agent-fleet/references/status_delta.py ${p.worktree}\` and read ONLY the commits it lists beyond the summary. ` +
    `Its notes are its own: never flip them or list them as yours. ` +
    (HANDED.includes(p.status)
      ? `Its path to main is the landing driver's (kb/Work PB6580: its train or its review, then its landing); your pull request merges on top of it, and a branch of it that has not landed by your landing lands with yours. `
      : `It returned unfinished, so its commits on your branch are reviewed with yours, and a branch of it that has not landed by your landing lands with yours. `)
}

// THE START SIGNAL (kb/Work PB5097): a group the wave has not started has no scratch directory, and a group with no report and no
// act in the coordination directory is `queued` to the loop's progress report (progress.py), never running and never a STALL. The
// implementer's scratch directory (MANDATORY-PRACTICES P16) is therefore its first act, made before anything else is read or run.
function startLine(g) {
  return `YOUR VERY FIRST COMMAND, before you read anything else, creates your scratch directory ${S}\\w${W}${g.letter.toLowerCase()}\\ (the spec's Scratch line): ` +
    `the loop reads that directory as the signal that your group has STARTED (a group with no scratch directory is reported queued, not running; kb/Work PB5097). `
}

function runGroup(g) {
  const ctl = { cancelled: false }
  return withCeiling(agent(
    AUTH + `You are the wave-${W} fix-lane implementer for group ${g.letter} (${g.notes}). ` + successorNote(g) +
    `Your dispatch spec is the file ${S}\\msg-w${W}-${g.letter.toLowerCase()}.txt — read it WHOLE and follow it exactly; ` +
    `it names your brief, codes, report path, scratch dir, gate and checkpoint protocol. ` +
    startLine(g) +
    `Before EACH new step ${STOP_LINE}checkpoint-commit, write STATUS.md NEXT and your report, and return status SPLIT. ` +
    RETURN_LINE,
    { label: `impl-${g.letter}-${g.lead}`, phase: 'Implement', agentType: 'cobol-implementer', isolation: 'worktree', schema: IMPL_SCHEMA, ...implModel(g) }
  ).then(r => r ? { ...r, letter: g.letter, lead: g.lead, notes: g.notes, codes: g.codes } : { letter: g.letter, lead: g.lead, notes: g.notes, status: 'NO-RESULT' })
    .then(r => settleGate(g, r, 'implementer', ctl)),
  CEILING_MIN, () => {
    ctl.cancelled = true
    log(`${g.letter}: no return after ${CEILING_MIN} min; recorded STALLED, the wave moves on (PB1704)`)
    return { letter: g.letter, lead: g.lead, notes: g.notes, codes: g.codes, status: 'STALLED' }
  })
}

function wakeAll() { const w = wake; wake = () => {}; w() }

// A settled result: recorded for its successor, and listed by who takes it next.
function onResult(g, r) {
  results.push(r)
  byLetter[r.letter] = r
  if (r.status === 'READY') staged.push(r)
  else if (HANDED.includes(r.status)) handed.push(r)
  log(`${r.letter}: ${r.status}; ${staged.length} READY for a train, ${handed.length} DONE for the review lane, ${queue.length} group(s) queued`)
}

function nextEligible() {
  const i = queue.findIndex(g => !g.after || !!byLetter[g.after])
  return i < 0 ? null : queue.splice(i, 1)[0]
}

async function worker() {
  while (queue.length > 0) {
    let g = nextEligible()
    if (!g) {
      if (running === 0) { g = queue.shift() }                    // a predecessor never ran: start the successor fresh
      else { await new Promise(res => { const prev = wake; wake = () => { prev(); res() } }); continue }
    }
    // ⛔ An agent that dies on an API error REJECTS rather than returning null. Before this try/finally, that rejection
    // escaped the worker with `running` still counted and no wake-up sent, so a same-file successor parked on `wake`
    // waited forever: wave 68 (2026-09-27) sat "running" for 16 h after its group U agent died. A rejection is now a
    // NO-RESULT like a null return, and the count and the wake-up happen whatever the outcome.
    running++
    let r
    try {
      r = await handOff(g, await runGroup(g))
    } catch (e) {
      r = { letter: g.letter, lead: g.lead, notes: g.notes, status: 'NO-RESULT', error: String(e && e.message || e) }
    } finally {
      running--
    }
    try {
      onResult(g, r)
    } finally {
      wakeAll()
    }
  }
}

phase('Implement')
await parallel(Array.from({ length: Math.min(CONC, queue.length) }, () => () => worker()))

log(`${staged.length} branch(es) READY for a train (${staged.map(r => r.letter).join(' ') || 'none'}) and ${handed.length} DONE for the review lane ` +
    `(${handed.map(r => r.letter).join(' ') || 'none'}): the landing driver takes each path to main (kb/Work PB6580)`)
return { results, staged: staged.map(r => ({ letter: r.letter, branch: r.branch, report: r.report })),
  handed: handed.map(r => ({ letter: r.letter, branch: r.branch, report: r.report, status: r.status })) }
