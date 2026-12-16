# DESIGN — The kept tools of the retired orchestrator loop

Scope: the designs of the tools that outlived the orchestrator loop (retired 2026-12-15): the two accounts, the id
allocator, the closed-rows ratchet, the budget estimator, the agent watcher, the session mailbox, and the structure of
the pipeline scripts (the self-test case layout, the gate's modules, the conformance statement's reader, the public-API
baselines, the import DAG and the lanes' classification). The loop itself is deleted; git history holds its design.
Section numbers are the original ones, because the scripts cite them. A change lands through a pull request and GitHub's
merge queue (`gh pr create`, then `gh pr merge <n> --auto`).

## 2. The coordination directory

`coord.coord_dir` is the one directory the sessions share, OUTSIDE every git worktree: `--coord DIR`, else
`COBOL_COORD_DIR`, else `E:\COBOL-coord`. It must be absolute on the host (the default is a Windows path, which on Linux
would name a private directory inside a checkout), and `coord_path` gives the path without creating it, for a reader
that stays read-only. It holds the allocator's reservations and lock (section 6), the meter readings and the owner's
grants (section 8) and the mailbox (section 15). `coord.locked` is its one short mutex (section 6).

### 2.1 Two Claude accounts

Two Claude accounts run at once: the OPERATOR session (`CLAUDE_CONFIG_DIR=C:\Users\brent\.claude-acct2`, account 2) and
the MYTHOS session (the default config dir, account 1). Every coordination tool takes the account as a parameter:
- **One resolver.** `account.py` is the only code that knows where Claude keeps its own files: the config dir is
  `CLAUDE_CONFIG_DIR` or `~/.claude`; the global config that names the signed-in account (`oauthAccount.accountUuid`) is
  `<config dir>\.claude.json` when the variable is set and `~\.claude.json` when it is not; a repository's transcripts are
  `<config dir>\projects\<repo key>\<session>`. PowerShell callers ask it (`account.py --field config_dir`).
- **The accounts table** is `model_rules.json` `accounts.list`: per account its name, config dir (null = the default)
  and weekly reset, plus any `quota` keys that differ. A config dir no row names is an error, so a third account is one
  row, and every tool picks it up.
- **Seeding a named account**: `model_rules.json` `accounts.seed` lists what its config dir carries
  (settings, plugins, skills copied from the default account when missing; the project memory junctioned to the
  default account's; the Claude in Chrome flags in its `.claude.json`; never the credentials).
  `scripts/account-profile.ps1 -ConfigDir <dir>` carries out `account.py --seed-plan` idempotently, and
  `account.py --seed-check` says what is missing (the session-start tooling check asks the same question through
  `account.seed_problems`). The Chrome bridge is the named pipe `claude-mcp-browser-bridge-<Windows user>`, per Windows
  user, so one pairing serves either account. Nothing reads the quota through it: the meter is the status line's cached
  `rate_limits` (section 8).
- **The auto-memory index's size is measured.** `<config dir>/projects/<main checkout's repo key>/memory/MEMORY.md` is
  in the first request of every agent and re-read on every turn. `account.py --memory-index` prints its size and exits 1
  over 6,000 characters, and `session_probe.py` prints that line at every session start.
- **Telemetry is per MACHINE.** Every account's user settings export to the one sink (`otlp_sink.py`, 127.0.0.1:4318,
  `~\.claude\telemetry`), and each `api_request` event names its account in `user.account_uuid`. A consumer that needs
  one account's spend filters on it (`budget.py`, `usage_report.py --account-uuid`). The sink answers HTTP/1.1 and keeps
  an exporter's connection open between exports, so the host holds one connection per exporting process, never a
  connect and a TIME_WAIT entry per export.
- **Coordination state is per account where it belongs to the account**: a meter reading carries its `account` field
  (section 8). The two sessions pass work through `<coord>\mailbox` with `mailbox.py` (section 15).
- **A session's lane is its account's**: `operator` or `mythos` (`mailbox.account_lane`: the config dir
  `operator-session.json` names is `operator`, any other is `mythos`).

### 4.9 Two pieces of the retired landing lane that stay: the shared-log opener and the merge queue's facts

**One opener of a file more than one writer appends to.** The C runtime's own append on Windows (`open(path, "a")`,
`os.O_APPEND`) is a seek to the end and then a write, two calls that are atomic neither across processes nor across
descriptors: two writers that both seek before either writes put their records at one offset, and the later overwrites
the earlier; a child that prints through a handle it inherited writes at that handle's own file pointer. So every file
that more than one process or thread appends to is opened through `detached.open_shared_log` (bytes) or
`detached.open_shared_text` (the same handle under a UTF-8 writer that translates nothing): the operating system's own
append, on Windows a handle whose only write access is `FILE_APPEND_DATA`, on POSIX `O_APPEND`, so every handle to the
file, inherited or not, writes at its end. A record is handed over in ONE `write` call, so it lands whole; two writers'
records can still interleave between writes. Its users today include the gate slots' wait ledger (`gate_slot.py`), the
worktree lease journal (`worktree_lease.py`), `run_probe.py`'s `stderr.txt`, the R2 collector's records, the fuzz
tools' result files and the telemetry sink's day file. `scripts/selftests/_tree/one_opener/test_no_plain_append.py`
holds the tree to it: it reads every live tool's syntax tree and fails on a file opened for appending any other way
unless its table names the append.

**One reader of GitHub's facts about the merge queue.** `scripts/orchestrator/queue_facts.py` is the only code that
asks GitHub about the open pull requests into `main` and the merge queue: `read` (each open pull request's head, queue
state and required checks), `live_heads` (the head of every current queue entry, which `cancel_superseded.py` reads) and
`fetch_bounce_results` (a merge-queue bounce's test results, which the gate's host reads, `gate_host.py`).

## 6. The allocator (`alloc.py`)

`python scripts/orchestrator/alloc.py devlog | pb N | code N | wave` prints the allocated value or the range
(`PB<n>-PB<m>`, `COBOL<n>-COBOL<m>`); `peek <kind>` prints the next free value without reserving, with
the truth-source detail. `--coord DIR` (or `COBOL_COORD_DIR`) and `--repo DIR` select the coordination directory
and the repository.

- **One rule per kind, in one place.** The next value is `max(truth, reserved) + 1`, where truth is read from the
  repository on every call:
  - `devlog`: the highest entry number in `DEVLOG/` (`devlog.py`'s reader; one file per entry);
  - `pb`: the highest `kb/Work/PB<n>.md`;
  - `code`: the ceiling of BOTH scans: every whole-word `COBOL\d{4}` in `src/**/*.cs` (outside `bin`/`obj`; the
    parser's series COBOL0001-COBOL0313 shares the prefix and sits below every other code) and every
    quoted `"COBOL\d{4}"` in `src/WiseOwl.Cobol.Editions/Diagnostics/DiagnosticCatalog.cs`. `session_probe.py` calls `alloc.py peek code --probe` and prints that line, so
    the rule exists once;
  - `wave`: the highest wave or train number in a report name, the dispatch ledger or the newest DEVLOG entries'
    labels (`alloc.wave_top`). It numbered the retired loop's waves; nothing asks for one now.
- **The lock** is `coord.locked(cdir, "alloc.lock")`, the coordination directory's one short mutex: an atomic create (`os.open` with `O_CREAT | O_EXCL`) holding the PID and time.
  A lock older than 60 seconds is stale (the allocator holds it for milliseconds) and is broken by an atomic rename
  to a unique name, so two breakers cannot both win. A waiter retries for 30 seconds, then fails loudly.
- **Reservations** persist in `alloc.json` (`{"devlog": n, "pb": n, "code": n, "wave": n}`), written to a temporary file and
  renamed, so a crash never leaves it half-written. A reservation is never returned: an unused id is a gap, which
  costs nothing, while a reused one costs a renumbering pass.
- Truth wins over a stale reservation file and a reservation wins over a truth that has not caught up (an id
  handed to a branch whose note has not landed yet): two branches in flight never get the same id.
- `seed <kind> <value>` raises the reserved mark (never lowers it), for values handed out outside the allocator.

## 7. The closed-rows ratchet (`inventory_ratchet.py`)

`python scripts/orchestrator/inventory_ratchet.py [--base REF] [--head REF|WORKTREE] [--repo DIR]` compares the inventory at
`head` (default the working tree) with `base` (default the merge base of HEAD and `origin/main`, the same default
as `audit_witness_loss.py`, whose `rows_at` it reuses).

- The CLOSED set is the rows whose `state` is `OK`. A row closed at `base` must still be closed at `head`
  (present, state `OK`).
- GAP may not rise: when the GAP count at `head` exceeds the count at `base`, every row that is GAP at `head` and
  was not GAP at `base` (a reopened row or a newly catalogued one) is an offender.
- **The excuse marker**: an offender is excused when a line ADDED between `base` and `head` in a `DEVLOG/` entry or in a
  `kb/Work/*.md` note reads `reopens-rows: <id-or-glob>[, <id-or-glob>...] — <reason>` (an ASCII ` - ` or `: ` is
  accepted in place of the dash; the reason must be non-empty; globs use `fnmatch`, so a catalog harvest can write
  `reopens-rows: SR-10.7.3-* — 10.7.3 harvested`). Only lines added in the range count, so an old note cannot
  excuse a future regression.
- Exit 0 green, 1 with the offending row ids printed, 2 when the inventory does not exist at `base`.

**Wiring:** nothing runs it but a hand run and its own tests (`test_inventory_ratchet.py`): it is in no gate audit and
no CI job. Wiring it into CI's `audits` job (with the `changes` job's `BASE`, as that job runs `audit_witness_loss.py`)
would change what a pull request must pass, so it is a decision of its own.

## 8. The budget estimator (`budget.py`)

`python scripts/orchestrator/budget.py [--json] [--now ISO] [--account NAME] [--coord DIR]` and
`python scripts/orchestrator/budget.py --record --weekly W --session S --session-reset ISO` (appends a reading).

- **One account.** Every estimate is one account's (section 2.1): the account `account.py` resolves from
  `CLAUDE_CONFIG_DIR`, or `--account NAME`. Its week starts at ITS weekly reset, the row's `weekly_reset` in
  `model_rules.json` (fixed instants, kept in UTC: account 1 Sunday 10:00 UTC, 03:00 Pacific in daylight saving time and 02:00
  outside it; account 2 Saturday 17:00 UTC, 10:00 and 09:00 Pacific) and its quota is the shared `quota` with the row's overrides. `--record` stamps
  the reading with the account.
- **Anchor.** That account's newest reading: the status line's cached `rate_limits` when measured in the current quota week, at any age (the
  meter shows whole percents, so a figure stands for hours; `budget.live_reading`; a present
  but malformed or future-dated file is reported in the output, `live_problem`, with the
  anchor's source and age), else `readings.json` (values the owner records with `--record`). Readings
  from before the account's current week's reset anchor nothing; the weekly base is then 0 from the reset. A reading
  with no `account` is ambiguous: it anchors nothing, and the output counts it
  (`unstamped_readings`) so a fresh `--record` replaces it.
- **Spend since the anchor** comes from the local telemetry sink (`usage_report.py`'s `events()` over
  `~/.claude/telemetry/<day>.jsonl`, reused, not re-parsed): every `api_request` after the anchor whose
  `user.account_uuid` is the account's (an event without the attribute is counted: it cannot be attributed, and
  over-counting only holds early; an unknown account id counts every event and says so), converted to weekly points
  per model with `model_rules.json`'s calibration (`tokens_per_point`, counting the token kinds named in
  `counted_token_kinds`).
- **Weekly estimate** = anchor weekly % + points since the anchor, bounded by the meter itself: the
  reading carries `seen_at`, the last time any of the account's status lines still showed that figure for that week.
  Because the meter shows whole percents, the week had not reached the next percent by then, so the estimate is at most
  the figure + 1 + the points spent after `seen_at`. Without the bound, a calibration that over-counts adds up while
  the figure stands for hours and the estimate runs past the meter, stopping work with quota unspent. The budget line says "still shown <age> ago" when the bound applies.
- **Allowance** = (day N + the days of the owner's grant in force for the account) × 14.3 % (day 1 starts at the
  account's weekly reset), capped at the weekly cap (`weekly_cap_pct`, 97 by the owner's instruction, kb/Work R69 §6).
  The plan's line is borrow 0 (kb/Work PB5357: an account above its day line holds until the line passes its
  reading, and spends its remainder by the late evening before its own reset). The owner's grant, recorded with an
  expiry in `<coord>/quota-grants.json` (`budget.record_grant`, which no command line calls since the landing driver
  was retired), is the one statement of borrowed days (`budget.grant_in_force`): no argument of any tool carries any. The output names the grant in force, or the expired newest one, or what is
  wrong with the grants file, and the plan's line beside the allowance in force (`plan_allowance_pct`).
- **The quota in force** is `Account.quota_at(now)`: the shared quota, the account row's `quota` keys, then each of
  the row's `quota_overrides` whose window holds `now` (`from` <= now < `until`). An override is the owner's dated
  special case: it carries the keys it sets and `_source`, the owner's words. `account.py` refuses an entry with no
  source, no quota key, an unknown key or a time without a zone. It lapses by itself at its `until`, so taking it
  back needs no second change. Every reader of the quota asks `quota_at`, so an override
  lands once and governs every `budget.py` call from then on, with no argument threaded through. The owner's grant
  reaches them the same way, and neither lifts the weekly cap.
- **Session estimate** = the anchor's session % (when its `session_reset` is still in the future) plus points since
  the anchor × `session_pct_per_weekly_pct`; after the reset it starts from 0 at the reset.
- **Decision**: `stop-week` when weekly ≥ the cap; `hold-day` when weekly ≥ the allowance; `hold-session` when the
  session estimate ≥ the soft stop (97 %); else `go`. The hard stop (99 %) is reported as `session_hard_stop_pct`. `resume_at`
  names when a hold ends.
- Output: `{weekly_est_pct, allowance_pct, plan_allowance_pct, headroom_pct, session_est_pct, decision, resume_at,
  week_start, day, borrow_days, grant, grant_expired, grant_problem, grant_note, account, telemetry_account,
  unstamped_readings, anchor, spend}`.

The estimate drifts from the meter between readings; each status line measurement re-anchors it. A reading refits
nothing: the constants change only when `model_rules.json` is edited. **The calibration is fitted to telemetry** (input,
output and cache-write tokens; cache reads excluded), not to the subagent tokens the Workflow tool reports, which
overcount about four-fold. Opus counts 1.6 M tokens per point, ratios between families kept, Haiku priced at its own
rate; `session_pct_per_weekly_pct` is 4.0. `test_budget.py` section 8 pins the fit to two readings, a thin fit because
the meter shows whole percents.

## 13. Watching agents

Watching an agent work is a read-only view of its transcript: it spends no tokens and starts and stops without
touching the agent.

### 13.1 The view (built)

- `watch_agent.py <agent-*.jsonl> [--once]` follows one subagent transcript (Workflow transcripts live under
  `<config dir>/projects/<repo key>/<session>/subagents/workflows/wf_*/`, the session's account's config dir,
  `account.py` `project_dir`). Per line: local time, the running count of model calls (one per message id), the latest
  call's context size, and each tool use's name with a 120-character summary of its input, or the first 200
  characters of assistant text. It reads only complete lines; a partial last line waits for its newline, and a missing
  file waits to appear. `--once` renders what is there and exits.

## 15. The session mailbox (`mailbox.py`)

The two attended sessions (section 2.1) pass work to each other through the mailbox. `<coord>\mailbox\README.md`
describes the protocol (kinds, processing, the wake-up watcher, the doorbell); this tool checks its message shape, which hand-built JSON gets wrong (a `\b` escape turns a path in `refs` into a
backspace, and unescaped backslashes make invalid JSON).
- `send` writes one whole message atomically into `to-<recipient>\` as `<yyyyMMdd-HHmmss>-<from>-<kind>-<slug>.json`;
  it refuses an unknown kind, a body over 900 characters, empty `refs`, a path ref that does not exist, any control
  character, and a `task` or a Mythos `dispatch` without the owner's approval quote or `--needs-owner`.
  `--unless-pending` sends nothing while the same kind and subject is open.
- `list`, `take` (prints the message; a malformed one is declined into `done\` with the reason, never acted on), `done`
  (adds `result` and MOVES the file, so an inbox is the open set), `watch` (returns when the inbox holds a message:
  the background watcher's body), `session` (reads or updates `operator-session.json` with the account from `account.py`).
- `from` is `mythos` or `operator` (`mailbox.PARTIES`, section 2.1).
- A message carries pointers (`refs`); the work register is `kb/Work/`.
- **Whether a watcher is armed is shown.** A watcher is a session's own background `mailbox.py watch --inbox <lane>`
  task, whose exit re-invokes that session; no hook starts one. `status` prints one line: this session's lane
  (`operator` under the config dir `operator-session.json` names; otherwise `mythos`), its open messages (count,
  oldest, any question, approval, task or needs_owner), and whether a `mailbox.py watch --inbox <lane>` process is
  descended from THIS session's Claude Code process (`coord.process_table`, one kernel snapshot on Windows, about 0.1 s;
  a watcher another session armed wakes that session, so it does not count). With none, the line names the command to
  arm one. `session_probe.py` prints the line at every session start, resume, clear and compaction, and so do `list` and,
  when no watcher is armed, `done`. A firing `watch` prints the re-arm command as it exits.
- **A watcher fires once per new message.** It exits each time it fires. `watch` fires only on messages new to its
  session: it records the ones it returned in `mailbox/delivered-<lane>-<session pid>.json`, keyed by the watching
  session's Claude Code process and pruned to the open messages. So a watcher stays armed beside a message the session
  has seen and cannot close yet, and a second session watching the same inbox is still woken by every message. A watch
  deletes the records of sessions whose process has ended. `send` warns when the recipient's inbox already holds
  messages open over 30 minutes (`mailbox.stale`).

## 16. The pipeline-scripts structure (kb/Work PB3726)

**Why.** Parallel branches that edit the same scripts meet where their hunks meet: an in-file self-test, a god class,
or a shared data table. The structure (kb/Work PB3726) takes the tests out of the scripts, splits the large scripts by
job, and stores `docs/CONFORMANCE.md` as one file per entry, so two branches that change different things edit
different lines or files and plain git merges them. `DESIGN-test-build-ci.md` §3.14.10 and section 3.17.4 point here.

1. **One job per module.** A module owns one mechanism and its one rule; a shared reader (a gate record, the
   conformance statement's sections) lives in one module, which every caller imports. The modules this section
   describes form the import DAG §16.10 shows, declared once in `scripts/script_layering.py` (`LINES`, `NODES`,
   `SPLITS`); its self-test reads each module's imports from its syntax tree and refuses an edge the DAG does not
   declare, and any cycle.
2. **One case per function, one fixture world per file, no case list in a script.** §16.2.
3. **No re-export.** A moved function is imported from its new module by every caller; no module forwards the old name.
   The checks that read a script's text for a definition (`self_tests.NET_KNOWN`, `self_test_arms.DECLARED`, a code
   comment's `path#Symbol` that the CITATIONS audit resolves) fail when that text moves.

### 16.2 Tests out of the scripts: the case layout

**Where a test lives.** The tests of a script `<root>/<path>/<name>.<ext>`, for each live-tools root `live_tools.ROOTS`
(`scripts/`, `.claude/`, `conformance-suite/harness/`), live in the directory `<root>/selftests/<path>/<name>/`:
`scripts/spec/conformance_source.py` → `scripts/selftests/spec/conformance_source/`, `scripts/gate.py` →
`scripts/selftests/gate/`, `conformance-suite/harness/run.py` → `conformance-suite/harness/selftests/run/`,
`scripts/linux-gate.sh` → `scripts/selftests/linux-gate/`. ONE rule, over the roots the runner already lists; no table maps
a test to its subject. A test whose subject is no file under a root (`test_held_analyzer_output.py` holds the BUILD to
succeeding while a process holds the source generator) lives in `<root>/selftests/_tree/<name>/`, the one directory whose
subject the layout rule does not look up.

**What a test directory holds.** `fixtures.py` (the subject's planted worlds: the scratch repository, the planted host,
the fake GitHub, the fabricated notes — built by functions, never at import) and one `test_<world>.py` per FIXTURE WORLD,
each holding one `case_<name>` function per case. A case is one scenario and its expectations about one
planted situation. A new case is a new `case_` function; a new world is a new
`test_` file; a new expectation about an existing case is an edit of that case alone. A helper used by one file is a
`_`-prefixed function of that file; one shared by several is in `fixtures.py`. A test double the tests of two subjects
share (`scripts/spec/fake_batches.py`, the fake Message Batches client of `audit_batch` and `transcribe_pdf`;
`scripts/gate_fake_host.py`, `FakeHost`, which `scripts/arch/perf_baseline.py`'s self-test also plants,
`git grep -n FakeHost -- scripts ':!scripts/gate.py'`) stays an ordinary module beside its subjects: it holds no case
and no expectation, so it is neither a test nor a fixture world, and a tool's own self-test may import it without
reaching into a `selftests/` tree (no module outside `selftests/` imports from one; the layout rule refuses it).

**Why a world per file and not a case per file.** The worlds are expensive (a scratch repository with a branch in every
lifecycle state, a planted gate host). A file per case would build each world once per case; a file per world builds it
once per file. A case that needs a world of its own builds it in the case, from a function of `fixtures.py`.

**How a test reaches its subject's internals: `selftest_cases.subject(__file__)`.** It derives the subject from the test
file's place by the rule above, puts the subject's directory first on `sys.path` (so the subject's own sibling imports
resolve as they do when it runs), imports it once and returns the module. A test reads and plants internals as attributes
of that module (`gate = selftest_cases.subject(__file__)`; `gate.Gate(fake_host, ...)`, `gate_host._no_slot`); nothing in the
subject is made public for a test, and no test file spells a `sys.path` edit of its own. A subject that is not Python
(`linux-gate.sh`, a `.js` workflow) is run as a process by its cases; `subject` refuses one. The path rule is ONE
function, `selftest_layout.subject_of(rel) -> str | None` (the test file's repository path to its subject's), which
`subject`, the layout rule and the static readers below all call.

**How a case file imports `selftest_cases` with no `sys.path` edit.** `scripts/selftest_cases.py` is one module for
every root (a case file under `.claude/selftests/` or `conformance-suite/harness/selftests/` imports the same one). The
runner starts every file under a `<root>/selftests/` tree with `PYTHONPATH` = `<repo>/scripts` prepended to the
environment's own, built in ONE place (the runner's environment for a case file, beside the encoding and clock
variables it already sets). Python puts the case file's own directory first, so `import fixtures` is the file's own
world and `import selftest_cases` is `scripts/`'s. `python scripts/self_tests.py --only <path> ...` runs
the named discovered files with their headers honoured; a case file run bare with no `PYTHONPATH` fails at its first
import. The static readers learn the same two facts from the
same functions: `source_reads._imports` resolves `import selftest_cases` in a file under
`selftests/` against `scripts/`, and reads the call `selftest_cases.subject(__file__)` as an import EDGE to
`subject_of(rel)` (`script_layering.py` reads only the declared modules' imports, and a case file declares none). So a
case file's static import closure holds its subject and everything the subject imports: `source_reads.import_closure` (the seed of `filter_population.py`'s build-needing self-test and of
`code_readers`) sees what the tests reach without a hand CODE_READS entry.

**The fixtures are self-test code to every audit that reads self-test code.** `scratch_repo.py`'s audit (THE AUDIT:
SPAWN, INIT, HELPER) reads a function as self-test scope only when its name says so, a whole
`test_*.py`, or a top-level function only self-test code refers to; a `fixtures.py` is none of these, and its functions
are called from other files. `scratch_repo.self_test_scopes` treats EVERY file under a `<root>/selftests/` tree
as whole self-test scope (the `standalone` reading, by the path, through `selftest_layout`), so a fixture that spawns
`git init` around the scratch-repository helper is refused as it is in a self-test. A planted case covers
each of the three readings: a `fixtures.py` that runs `git init` directly (the audit RED), a case
file whose closure must include its subject's imports (the closure holds them), and a case file run bare (it fails).

**The collector: `scripts/selftest_cases.py`**, the one runner inside a case file: `run(module) -> int` finds every
`case_*` function of the module, runs them in NAME order (which is also the order the file keeps them in), gives each a
fresh `Expect` (`expect(label, ok, detail="")`), prints `PASS`/`FAIL` per label,
counts an exception as a FAIL of that case with its traceback, counts a case that made no expectation as a FAIL (a case
that returns early before its first `expect` passes nothing), refuses a module with no case (exit 1: an empty file is
not a pass), and ends with the
verdict line `=== <file>: PASS|FAIL (n cases, m expectations) ===` and the exit code; `subject(path)` as above. The case's
`expect` is callable as `expect(label, ok, detail)` and has `expect.equal(label, got, want)` for the comparison most
expectations are (the layout rule holds both to the cases). The scratch directories a case makes through
`scratch_repo.scratch_dir` are removed when the process ends, whatever the way out (that function's own `atexit`), so
the collector holds no cleanup list of its own. A test file
ends `if __name__ == "__main__":` with `ensure_utf8()` (the UTF-8 switch every entry point calls first) and
`sys.exit(selftest_cases.run(sys.modules[__name__]))`. There is no decorator or registry. Sorted order makes the insertion point of a new case its name, so two branches that add cases meet only when
their names are adjacent, where an append-point list would conflict every pair.

**How the runner finds them.** `scripts/self_tests.py`'s discovery rule (b) runs a tracked `test_*.py` bare, so a case
file is found the day it is added, and the gate's self-tests, `linux-gate.sh`'s `selftests` leg, CI's `linux-self-tests` and
`windows-self-tests` jobs and the nightly run the runner and name nothing. Reuse traces what each file reads: a
change to the subject or to `fixtures.py` re-runs every file of the subject, a change to one case file re-runs that
file, and the PASS store, the lanes' TOOLING_READS proof and the clock proof apply per file, because each case file is
a standalone test to the runner. A `# SELF-TEST-PLATFORM:`,
`# SELF-TEST-NEEDS:`, `# SELF-TEST-CLOCK:` or `# SELF-TEST-POPULATION:` header applies per file, so a Windows-only world
is one file with the header while the rest of the subject still runs on Linux.

**The layout rule: `scripts/selftest_layout.py`**, which `self_tests.py` calls on every run before it runs anything, and
whose refusal is the run's RED verdict (`=== SELF-TESTS: RED — layout: … ===`), so no run of the runner runs the self-tests of a
tree that breaks it. It refuses, over every live root:
- a directory under `<root>/selftests/` whose subject (the rule above) does not exist, or whose Python subject still handles
  `--self-test` (`self_tests.py_handles_flag`, read from the syntax tree) or defines a `self_test`;
- a file under `<root>/selftests/` that is neither `fixtures.py` nor `test_*.py`;
- a `test_*.py` there that does not end in the `selftest_cases.run` call, defines no `case_` function, keeps its `case_`
  functions out of name order, defines two top-level functions of one name (Python keeps the second silently: two
  branches that each add `case_x` would otherwise lose one with no conflict), defines a top-level function that is neither
  `case_*` nor `_`-prefixed (a `test_x` the collector would never call), or calls `expect(` outside a `case_` function (a
  module-level expectation is a case list again);
- a `fixtures.py` that defines a `case_` function or calls `expect(`;
- a module outside `<root>/selftests/` that imports `selftest_cases` or any module under a `selftests/` tree;
- **THE RATCHET:** the SET of Python files under the live roots and outside `selftests/` that still hold a self-test
  differs from `REMAINING`, the set `selftest_layout.py` declares — a tuple of repository paths, ONE PATH PER LINE in
  sorted order. A file holds a self-test when it handles `--self-test`, is a standalone `test_*.py` the runner runs bare,
  or defines a top-level `self_test*` or `*_arms` function (the eight `scripts/docchecks/*.py` modules, reached only
  through `doc_audits.py`: a delegate is counted, or a conversion that deletes the caller would stop running it with no
  count changing; the rule is the name, so it needs no resolution of who calls it). A path in the tree and not in the set is a new in-file self-test,
  refused; a path in the set and not in the tree is a conversion, or a deletion, that did not remove its line, refused.
  **Why a set and not a count.** The first draft held one exact integer. Two branches that each change the population
  (two conversions, or a conversion and an unrelated branch that deletes a self-tested script or adds a new module with
  its cases) then both edit that one line: git reports a conflict, or, when both wrote the same number, merges clean
  while the count is now wrong, and the second branch's merge group goes red on a count it could not have known. A set keyed one path per line makes
  each branch's edit its OWN lines: two conversions of different subjects merge with plain git, a branch that deletes a
  self-tested script removes its own line, and the rule still refuses both a new in-file self-test and a stale entry.
  No branch needs to know what another in-flight branch did to the population. Two branches meet only when they
  remove ADJACENT lines, a one-line conflict resolved by keeping both removals.

**The arms a design names.** `scripts/self_test_arms.py` (`DECLARED`) holds the labels a design requires
of a pipeline self-test, read from the script's source. For a converted subject it reads the subject's test directory
instead and requires each named arm as a `case_<name>` function (a label becomes its case name, lower-cased with every
run of non-identifier characters an underscore), so a converted subject's `DECLARED` entry holds case names. A
deleted case still exits 0; the arm check is what sees it.

**The `--self-test` entry points.** A converted subject has no `--self-test` handler and no `self_test` function: the
layout rule refuses a `selftests/` directory whose Python subject still has either. CI and the gates run the runner and
name no self-test. **Four compiler tests still run or read script self-tests**: `AnnexA2UndefinedListDriftTests.cs`
runs `scripts/spec/extract_annex_a2.py --self-test`; `ArchReviewFleetDriftTests.cs` runs `--self-test` of
`scripts/arch/r2_subsystems.py`, `r2_inputs.py`, `r2_collect.py`, `r2_cost.py` and `file_census_notes.py` and asserts
each verdict string; `ArchCensusDriftTests.cs` reads the arm labels of `scripts/arch/census.py` and
`DerivedVerdictDriftTests.cs` those of `scripts/spec/derive_verdict_batch.py` through `SelfTestArmSource.AssertDeclares`.
**The discovery net's known list** (`self_tests.NET_KNOWN`: `orchestrator/test_alloc.py`, `hooks/tooling_check.py`,
`hooks/session_start.py`, `hooks/test_forbidden_commands.py`, `guard-population.sh`, `selftests/gate/test_verdicts.py`,
`self_tests.py`, `conformance-suite/harness/generate.py`) names files whose self-test the net must find. Two **tools
whose names start with `test_`** (`test_population.py` and `test_leg_report.py`, which a gate or CI runs) each handle
their own `--self-test`, so the runner's rule (b) does not run them bare as tests. PowerShell and bash self-tests keep
the runner's own rules (§16.12).

**The standalone tests.** The `test_*.py` files beside their subjects (`test_alloc.py`, `test_budget.py`, …) are
self-tests outside `selftests/` and are members of `REMAINING`.

### 16.5 `gate.py` → the gate's modules (`scripts/`), in two steps

`gate.py` is the hottest script and holds the hottest class: `Gate`, 944 lines and 43 methods, took 131 of the file's 367
hunks in 14 days. The module-level split alone would leave that class whole, so it is two steps: the module split,
then the class split. The CLI is unchanged in both: `build-local.ps1`, `build-local.sh`, `gate.py --await`,
`gate.py --audits-only` and `gate.py --rederive` keep their command lines.

**Step 1, the module split:**

| Module | The job it owns | What moves there |
|---|---|---|
| `gate_verdict.py` | THE verdict vocabulary and its one reader: GREEN, RED, BUSY, HUNG, NOT RUN and its causes, a Reading, what a host's and an audit's verdict line says | `VERDICT`, `BUSY`, `EXIT_BUSY`, `NOT_RUN`, `NotRunCause`, `NOT_RUN_CAUSES`, `UNCLASSIFIED`, `_NOT_RUN_TAG`, `GREEN_VERDICT`, `NOT_RUN_SHOWN`, `Reading`, `not_run`, `read_verdict`, `result_outcomes`, `HOST_PASSED`, `AUDIT_REASON`, `audit_reasons`, `ENVIRONMENT`, `BRANCH`, `GREEN_READING`, `BUSY_READING`, `RED_READING`, `HUNG`, `HUNG_READING`, `Outcome`, `HostRun`, `Ending` (step 2) |
| `gate_runs.py` | THE run store: a run's directory, record, pid, spawn and lock, how a run is named, found, kept and read, the await | `RUN_ROOT`, `RUN_DIR`, `RUNS_LOCK`, `RUNS_LOCK_WAIT_S`, `KEEP_RUNS`, `VERDICT_FILE`, `ORIGINAL_VERDICT_FILE`, `PID_FILE`, `SPAWN_FILE`, `START_WINDOW_S`, `RUN_LABEL`, `LOG_FILE`, `AWAIT_PENDING`, `AWAIT_PENDING_EXIT`, `AWAIT_WAIT_S`, `RECORD_SCHEMA`, `SCHEMA_WHOLE`, `SCHEMA_NOTES`, `LANDABLE_SCHEMA`, `LANDING_FIELDS`, `write_pid`, `read_pid`, `write_spawn`, `read_spawn`, `_read_pid_file`, `_RUN_STAMP`, `run_age_s`, `gate_starting`, `read_record`, `record_schema`, `predates_landing`, `_record_exit`, `resolve_run`, `lock_of_run`, `gate_phase`, `gate_running`, `lock_running`, `watch`, `launch_and_follow`, `run_started`, `measuring_runs`, `run_order`, `run_dirs`, `LiveGate`, `live_gate`, `RUNNING`, `STARTING`, `DIED` |
| `gate_audits.py` | THE audits: the list, and the audits-only run's verdict lines | `AUDITS` (four today: BUILD TARGETS, CONFORMANCE SUITE, EDITION GATES, RULE CHAINS), `AUDITS_VERDICT`, `ABSENT_AUDIT` |
| `gate_host.py` | THE real machine the gate runs on: git, the slot, the audit processes, the build, the listings, the test hosts and their one environment, the bounce results | `FIRST_CLASSES`, `ONLY_CASES`, `CI_BOUNCE_RESULTS`, `GATE_CONFIGURATION`, `BESIDE`, `LOCK_NAME`, `WEIGHTS`, `STACK_TOOL`, `STACK_SAMPLE_S`, `Spawn`, `_no_slot`, `_Live`, `Host` (its test hosts waited on by the hang watchdog: `watched`, `hang_window`, `sample_stacks`), `host_env` |
| `gate_watchdog.py` | THE hang watchdog: a test host's idle window from the committed weights, the idle rule over its tree's CPU and its files, and the naming of the hung test and its code from a `dotnet-stack report` | `HANG_FACTOR`, `IDLE_CPU_FRACTION`, `POLL_S`, `Window`, `window_for`, `Hang`, `Watchdog`, `named_tests`, `stack_modules`, `module_paths` |
| `gate.py` (stays, the driver) | The one gate: `Gate`, its outcome and record, `main` | `Gate`, `print_flush`, `rederive_main`, `main` (and the module's own `REPO`, as every script has; `Outcome` and `Rederived`, `Carry` moved with step 2) |

**As built: the tiers, and four names the table moved.** The four modules are layered `gate_audits` < (`gate_verdict`, `gate_host`) < `gate_runs` < `gate` (`script_layering.py` `LINES`): `gate_verdict.audit_reasons` and `gate_host.Host` read `AUDITS`, and `gate_runs.lock_of_run` asks `Host` where a worktree's gate lock is. So `LOCK_NAME` (the lock file's name) and `Spawn` (the type of the slot's spawn function) are `gate_host`'s, not the run store's, which would have made `gate_host` and `gate_runs` import each other; `RUNNING`, `STARTING` and `DIED` (a run's phases) are `gate_runs`'; `ENVIRONMENT`, `BRANCH` and the three Readings are `gate_verdict`'s. `REPO` is each module's own line (`Path(__file__).resolve().parents[1]`, as in twenty scripts), so no module imports the driver. `gate_host` also imports `lane_classification` (to classify a change) and `coord.NEVER_WORK`, two lines the DAG now declares. The trx a test host writes is `gate_host.py`'s, so `test_population.TRX_WRITERS` and the `dotnet test` caller audit name `gate_host.py`.

`FIRST_CLASSES` and `ONLY_CASES` are the names of the channels to the C# test host: their VALUES (the environment
variable names) are a contract with `tests/_shared/Gate/` and do not change. Outside the gate's own modules, the
importers today are `scripts/arch/perf_baseline.py` (`gate`, `gate_runs`; its self-test plants `gate.Gate` over
`gate_fake_host.FakeHost`), `gate_fake_host.py` (`gate_host`, `gate_legs`), `preflight.py` (`gate_host`, `gate_legs`, `gate_verdict`),
`linux_gate_record.py` (`gate_verdict`) and `gate_differential.py` (`gate_host`, lazily); `build-local.ps1` and
`build-local.sh` run `gate.py`. `self_test_arms.py`'s `DECLARED['scripts/gate.py']` reads case names.

**Step 2, the `Gate` class split.** `Gate` keeps the run and its verdict; three collaborators it holds take the
three mechanisms its methods mix, each a class in its own module constructed by `Gate.__init__` from the host, the run
root, the clock and `say`:

| Module · class | The job it owns | `Gate` methods that become its methods |
|---|---|---|
| `gate_reuse.py` · `PassCarry` | What a recorded run lets this run reuse: the facets of a pass, the carried passes, the passes recorded, a re-derivation | `reusable`, `facets`, `carry`, `record_passes`, `rederive`, `_rederived_keys`, `_listing_at`, `write_rederived`, `red_explained`, with `Rederived` and `Carry` |
| `gate_generated.py` · `Generations` | The generated targets a gate brings up to date, hands to their dependents and checks after them | `_generate`, `_handed`, `_check_generated`, `_all_up_to_date`, `_generated_detail`, and the `_generations` field |
| `gate_legs.py` · `Legs` | The test populations: the plan, the listings, the first classes, the hosts, the population check, the walls and concurrency the record reports | `_plan`, `_pool_listings`, `_listings`, `_first`, `_keep_unreadable`, `_run_hosts`, `_check_populations`, `_assembly_walls`, `_concurrency` |
| `gate.py` · `Gate` (stays) | The run: its stages in order, the audits and lanes, the work beside it, THE one place a verdict is written | `__init__`, `_base`, `run`, `_reused`, `_gate`, `_audits`, `_audits_known_red`, `_audit_red`, `_inert`, `_tooling`, `_tested`, `_verdict`, `_finish`, `_record`, `_record_growth`, `_beside`, `_join_beside`, `new_run`, `previous_run`, `_prune` |

The rule the class split holds: a collaborator returns what it found (a value, or the verdict it reached as a value) and
never calls back into `Gate`; `Gate._finish` stays the ONE place a verdict line and record are written. The moved
methods reach across the new boundaries at seven places (an AST walk of every `self.<attr>` in each moved method), and each is decided:

| Edge today | Decided |
|---|---|
| `_generate` → `Gate._finish` and `Gate._join_beside` (a generated target RED) | `Generations.generate` returns the failure as a value (`GenerationFailed`, the exception's type and text); `Gate._gate` joins the work beside and finishes RED with it |
| `_all_up_to_date` → `Gate._finish` | returns its early verdict as a value; `_gate` finishes with it |
| `_first` → `Gate.previous_run` | `Legs._first` takes the previous run's directory as an argument; `Gate` passes `self.previous_run(run)` |
| `_generate` → `facets` (`PassCarry`) | `Generations.generate` takes the facets as an argument; `Gate` computes them through its `PassCarry` |
| `record_passes` → `_generations` (`Generations`' field) | `PassCarry.record_passes` takes the generations' outputs as an argument (`Generations.outputs()`); `PassCarry` never reads `Generations` |
| `_pool_listings`, `_run_hosts` → `_handed` (`Generations`) | `Legs` is constructed with the `Generations` instance and calls its `handed`: a downward edge, so `gate_legs` sits above `gate_generated` |

**As built.** The collaborators are `Gate.passes` (`PassCarry`), `Gate.generations` (`Generations`) and `Gate.legs` (`Legs`), and their methods lose the leading underscore (a collaborator's own API: `PassCarry.reusable`, `.carry`, `.record_passes`, `.rederive`, `.write_rederived`; `Generations.generate`, `.handed`, `.check_generated`, `.all_up_to_date`, `.detail`, `.outputs`; `Legs.plan`, `.pool_listings`, `.listings`, `.first`, `.run_hosts`, `.check_populations`, `.assembly_walls`, `.concurrency`). Four things the table did not say. (1) `Outcome` and `HostRun` are `gate_verdict`'s: every collaborator fills fields of the outcome it is handed (`out.keys`, `out.first`, `out.populations`), so the record's shape sits below all three, with the verdict vocabulary it is made of. (2) A collaborator that reaches its own end returns a verdict as a value: `Ending(verdict, detail, code)`, a `NamedTuple` of `gate_verdict`, which `Gate._finish` writes (`Generations.all_up_to_date`); a generated target that failed returns `GenerationFailed(kind, text)`, which `Gate._gate` joins the work beside and finishes RED with. (3) `Legs.first` takes the previous run's directory (`Gate.previous_run`, which stays: it reads the run store) as its argument, `PassCarry.record_passes` takes `Generations.outputs()`, `Generations.generate` takes the facets (`PassCarry.facets`), and `Legs` is constructed with the `Generations` it hands the hosts: the seven edges decided above, and no eighth. (4) The tier line is `gate_audits` < (`gate_verdict`, `gate_host`) < `gate_runs` < (`gate_reuse`, `gate_generated`) < `gate_legs` < `gate`.

So `gate_reuse` and `gate_generated` are one tier whose modules never import each other, `gate_legs` the tier above
them, and `Gate` above all three; `script_layering.py` declares that line (section 16.10 of this document) and refuses
any other edge.

### 16.8 `docs/CONFORMANCE.md`: one file per entry, one reader, a rendered whole

`docs/CONFORMANCE.md` is the conformance statement, the documentation §2023:4.2.16 requires of the implementor-defined
choices. It was one large tracked file that 123 of 792 landings in 14 days edited, most of them as a whole. It is now a
rendered view of one source file per entry under `docs/conformance/`, with one reader and one renderer, built in four
steps (A, B1, B2, C), all landed.

**The reader (step A).** `scripts/spec/conformance_source.py` is the one module that opens the statement's storage.
`load(root) -> Conformance` renders the sources (`read_sources`) and parses the result; `Conformance` answers
`.section(number)` (heading, preamble, entries, epilogue), `.rows(number)`, `.text`, `.keys`, `.determinations()`
(sections 3 and 3.1), `.a1_determinations()`, `.a1_rows()`, `.a1_rows_at()` and `.derivation_rows(number)`. Its readers:
`docchecks/register.py`, `docchecks/facts.py`, `docchecks/design.py`, `docchecks/inventory.py`, `audit_annex_a1.py`,
`audit_batch.py`, `audit_code_citations.py`, `inventory_view.py`, `phase_b_batch.py`, `conformance_1985.py`,
`conformance_doc.py` and `differential_fuzz.py`. `inventory_schema.py` reads the registers' extract
(`tests/version-matrix/conformance-register.json`, written by `doc_audits.py --write-register`), never the Markdown, and
so does `conformance-suite/harness/generate.py` through `Schema.register_items`; `conformance_source.py` is in no
compiler test's import closure, and no compiler test reads the statement.

**The regular shape (step B1).** Every section has one kind (`conformance_source.KINDS`): BULLETS (3, 3.1: each entry
`- **D-<KEY>`), TABLE (2, 3.2, 5, 7, 8, 9.1: a row keyed by its first cell, backticks stripped) or BLOCKS (4: `#### <key>`
blocks in written order); every other numbered section is PROSE, its whole text a preamble, a table in it included.
A section's text is its preamble, its entries in natural key order (`natural_key`: `DOC-A.1-9` before `DOC-A.1-10`),
for a table section the bodies of rows with extended prose under `#### <key>`, then an optional epilogue after the
marker line `<!-- conformance: epilogue -->`. A key is unique in the whole statement, and every key is an anchor.
`render_section` is the one layout, and `check` refuses a document that is not `render` of its own parse. The extract
lists `annexA1` and `derivations` in natural key order whatever the document holds (`docchecks/register.build_extract`).
`audit_annex_a1.py` counts a row body's `#### DOC-A.1-<n>` heading as its row's own key, and the CITATIONS audit reads no
context across table rows (`audit_code_citations.context_of`).

**The storage (step B2).** `docs/conformance/` holds one directory per section, named by its number: `index.md` (JSON
frontmatter values, one `<name>: <value>` a line, `conformance_source.frontmatter`: `heading:`, and for a table
section `columns:`; the body is the preamble), an optional `epilogue.md`, and for a section with entries one file per
entry named by its key (`conformance_source.file_name`: an en dash in a key, an A.3 range such as `28–30`, is stored
as `28-30.md`, so every tracked path is ASCII). A determination's file is the bullet as written, with no frontmatter;
a row's file holds `cells:` and, for a row with extended prose, that prose as its body; a section 4 block carries
`order:`. The text before section 1 is `docs/conformance/head.md`. Two changes that edit different entries touch
different files and plain git merges them (kb/Work PB5110: no custom merge driver). Two that add the same new numbered
section fail `conformance_doc.py --check` in the merge group.

A section may be partly COMPUTED: an index whose frontmatter names a generator of `conformance_source.GENERATORS`
(`generated:`) has the generator's text appended to its preamble in the rendered whole, and the generator's findings are
the sources' findings. Section 9 is the one such section: `scripts/spec/conformance_1985.py` computes the COBOL-85
claim from the 1985 inventory and holds section 9.1's rows to the rules the claim does not support, both ways
(DESIGN-spec-conformance-review.md section 10.2, slice 6). `load` reads the frame alone, so a reader does not pay for
the inventory view. A computed text is never committed.

**`scripts/spec/conformance_doc.py`** renders the whole: the sections in number order, each heading, preamble, entries
(section 4 by `order:`), a table section as a Markdown table with `columns:` as its head followed by its rows' bodies,
then the epilogue. `--out <path>` writes it; `--check` renders in memory and refuses a malformed frontmatter, a
duplicate key or section number, a key that is not its file's name, a row whose cells are not its columns, two blocks
of one `order:`, an entry file in a prose section and a stray file or directory (`conformance_source.problems`).

**The rendered whole is a view, not tracked.** `docs/CONFORMANCE.md` is a row of `scripts/rendered_views.py` `VIEWS`,
gitignored, and `session_probe.py` renders it at every session start. Every in-tree FILE view (`View.stamped`) carries a
first line written by `rendered_views.stamp_line`: `<!-- GENERATED by <generator> from <sources>; body sha256
<digest>. Do not edit: edit the sources and run python scripts/rendered_views.py <name>. -->`. Rule (e),
`rendered_views.edited`, is RED when a file at an in-tree view's path has no stamp or a body whose digest is not the
stamp's, and a render refuses to overwrite such a file, so a hand edit is neither lost nor trusted. A view that is
merely stale (its sources changed, its body untouched) is not RED; the next render replaces it. A tracked render was
considered and not taken: every determination's change would carry the whole file again, and two renders that git
merges line by line differ from the render of the merged sources (rendered_views rule (a), DESIGN-test-build-ci.md
section 3.17.4). Markdown LINKS name `docs/conformance/`, whose static `README.md` GitHub shows as the directory's page.
The 62 product strings that name `docs/CONFORMANCE.md` name the published statement, which is the rendered view in every
checkout and in every package (step C).

**Citations name sections and anchors, and are checked.** About 4,200 mentions name the statement by section and
anchor (`docs/CONFORMANCE.md §3 D-SWK`, `docs/CONFORMANCE.md#DRV-GR-14.9.5.4-11`); the renderer keeps the section
numbers and makes every key an anchor, so each names one place. The CITATIONS audit's conformance arm
(`audit_code_citations.conformance_findings`, kind `CONFORMANCE`, against `conformance_sections` and `Conformance.keys`)
resolves every `CONFORMANCE.md §N` and `CONFORMANCE.md#ANCHOR` in the files it reads, with no baseline. An anchor <!-- citation-audit: example -->
followed at once by `<` or `{` is a template (`#DOC-A.1-<n>`), not a citation; a line carrying `citation.EXAMPLE_MARKER`
shows a refused form on purpose; and a kb/Work note's body is not its population. The inventory records and case tables
under `tests/version-matrix/` and `tests/doc-facts/` are the inventory audit's (`docchecks/inventory.py`), not this
arm's.

**The published statement (step C).** `CobolPackConformanceStatement` in `Directory.Build.props`, joined to NuGet's
`TargetsForTfmSpecificContentInPackage`, runs only inside a pack: it renders the statement UNSTAMPED (the stamp's
remedy names a checkout's command) and packs it at `docs/CONFORMANCE.md` as a `TfmSpecificPackageFile` in every packable
project, beside `LICENSE`. A malformed entry file fails the pack with `conformance_doc.py`'s refusal (MSB3073).
`docs/manual/` is hand-written Markdown that nothing builds; its index says the packages carry the statement.
Publishing a package is the owner's (CLAUDE.md, Ownership).

### 16.9 `PublicAPI.Unshipped.txt`: one order, one module, no driver

The public-API baselines have no custom merge driver (kb/Work PB5110): the files merge by plain git.
`scripts/public_api_baselines.py` is the one module of the baselines' rules: `SYMBOL_BASELINE`, `is_symbol_baseline`,
`baseline_texts`, `baseline_duplicates`, `baseline_stops` (the duplicate rule over a branch's tree) and
`order_problems`, with `--check` (the tree's baselines: no duplicate, every Unshipped in order) and `--write` (puts each
Unshipped baseline in order). `--check` runs by hand; it is no gate audit and no CI step. Its cases are under
`scripts/selftests/public_api_baselines/`.

- **No symbol twice.** Plain git keeps a symbol twice when two branches add it at different places, and RS0025 fails
  the Release build on one (CI's merge group builds Release). `baseline_duplicates` finds one first.
- **An Unshipped baseline is in one order**: the `#nullable enable` header, then the lines in ordinal order (`#` 0x23
  and `*REMOVED*`'s `*` 0x2A sort before every symbol, so one ordinal sort keeps the header first). Two branches that
  add different symbols insert them at different places, which plain git merges; two that add the same symbol make the
  same edit. The order is this module's, whatever order the RS0016 code fix inserts a line in.
- `PublicAPI.Shipped.txt` keeps its order: it feeds the runtime ABI pin's `runtime-hash` line by line
  (`scripts/abi_pin.py`) and changes only at a release.

### 16.10 The import DAG

The import DAG the splits created, which `script_layering.py` holds (its `LINES`, `NODES` and `SPLITS` are the one
declaration; an arrow is "imports", a module imports only what is to its left on a line it stands on, a comma joins one
tier whose modules never import each other, every module of `scripts/orchestrator/` may import the gate's modules of
`scripts/`, and a module not drawn here is not constrained):

    scripts/:              gate_audits ← gate_verdict, gate_host ← gate_runs ← gate_reuse, gate_generated ← gate_legs ← gate
                           lane_classification ← source_reads, inert_watch ← inert_lane
                           lane_classification ← gate_host ← gate
                           gate_watchdog ← gate_host ← gate_legs ← gate
    scripts/orchestrator/: coord ← gate_host

`gate_host` imports `lane_classification` to classify a change, `gate_watchdog` to wait on its test hosts, and
`coord.NEVER_WORK` to measure a tree without the paths that are never work. A module whose split has not landed STANDS
FOR the modules its split creates (`SPLITS`: `gate`, PB5411; `inert_lane`, PB5398; both landed): its own imports are
that split's to check, and an import of it is allowed wherever an import of one of those modules is. A declared module
must exist, and a split is all or nothing (once one module of a split exists, every one does).

### 16.12 `inert_lane.py` → the lanes' modules (`scripts/`)

`inert_lane.py`'s hunks meet in the `Classification` class and the `CLASSIFICATION` data: the one place every new READ, CODE_READS or TOOLING_READS path is declared, appended at the end
of its category by every branch.

| Module | The job it owns | What moves there |
|---|---|---|
| `lane_classification.py` | THE lanes and the one classification of a path: the declaration and the classifier, and the git reads of the paths it classifies | `REPO`, `listing_glob`, `under`, `MARKDOWN_ENTRY`, `LANES`, `TEST_FREE_LANES`, `Lane`, `Classification` (with `order_findings`), `CLASSIFICATION`, `changed`, `tracked` |
| `source_reads.py` | What a build file, a compiler test's source or a script reads, statically: MSBuild `Exec` and properties, `TestRepo` calls, C# string lexing, the paths a declaration file names for a test, a Python import closure, the Markdown readers | `EXEC_RE`, `PROPERTY_RE`, `MSBUILD_REF_RE`, `SCRIPT_TOKEN_RE`, `TEST_REPO_RE`, `TEST_REPO_PREFIX`, `STRING_LITERAL_RE`, `SCRIPT_NAME_RE`, `ENUMERATE_RE`, `_repo_call_path`, `_repo_call_prefix`, `_listing_glob`, `path_literal_re`, `_build_readers`, `_test_readers`, `static_dir`, `static_names`, `_imports`, `_module_files`, `import_closure`, `PATH_DECLARATIONS`, `_declared_readers`, `code_readers`, `TESTS_MAY_NAME_MARKDOWN`, `STRING_START_RE`, `DOCS_WALK_RE`, `TREE_SCOPE_RE`, `_blank`, `csharp_parts`, `_lex`, `_lex_string`, `_balanced`, `markdown_readers` |
| `inert_watch.py` | The inotify watch of a whole-population test run | `IN_OPEN`, `IN_Q_OVERFLOW`, `IN_ISDIR`, `EVENT`, `WATCH_VERDICT`, `Watch`, `watch` |
| `inert_lane.py` (stays, the CLI) | `check`, `classify`, `watch`, `main` | `check(classification, root)`, `main` |

**Layout notes.** `Classification.check` needs the static reads and `source_reads.py` needs `under`, so the method would have been a cycle: `check` is a function of the CLI, taking the classification, and `Classification.order_findings` (the order rule) is called from it. `under` calls the listing-pattern glob, so `listing_glob` lives in `lane_classification.py` and `source_reads.py` imports it. `tracked` and `changed` are the classifier's own git reads (`watch_dirs` and `classify`'s input), so they and `REPO` live there too, and the CLI holds no `wiring` audit: it was the self-test's alone and is `scripts/selftests/inert_lane/test_wiring.py`. The three case files of the classification, the static reads and the watch stay in `scripts/selftests/inert_lane/`, importing the module that owns what they test. The gate imports `lane_classification` (its own line in `script_layering.py`).

The CLI and its commands did not change: `classify` (a change's lane), `watch` (which `linux-gate.sh` runs around its
test legs) and `check` (every entry names a tracked path, every category is in key order, every build step and compiler
test that runs a script is CODE_READS; it is no gate audit today and runs by hand). Every category of `CLASSIFICATION`
is in key order and `check` refuses a category out of order, so two branches that each declare a path add it at
different places and plain git merges them. The importers today (`rg -l "inert_lane" scripts .claude .github`):
`buildgraph.py`, `doc_audits.py`, `self_test_clock.py`, `self_test_inputs.py`, `selftest_layout.py`,
`toolchain_audit.py`, `spec/work.py` and `linux-gate.sh`.

## 17. Pointers

### 17.7 The gate's audits alone

Moved: DESIGN-landing-pipeline.md section 5.2 (`gate.py --audits-only`).
