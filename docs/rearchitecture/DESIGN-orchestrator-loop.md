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
the MYTHOS session (the default config dir, account 1). So the account is a PARAMETER of every coordination tool, never
an assumption:
- **One resolver.** `account.py` is the only code that knows where Claude keeps its own files: the config dir is
  `CLAUDE_CONFIG_DIR` or `~/.claude`; the global config that names the signed-in account (`oauthAccount.accountUuid`) is
  `<config dir>\.claude.json` when the variable is set and `~\.claude.json` when it is not; a repository's transcripts are
  `<config dir>\projects\<repo key>\<session>`. PowerShell callers ask it (`account.py --field config_dir`), they never
  join `$HOME\.claude` themselves.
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
- **The auto-memory index is capped**. `<config dir>/projects/<main checkout's repo key>/memory/MEMORY.md`
  is in the turn-1 request of every agent and re-read on every turn of every session, so it holds only the anchors, the
  START HERE lines (`start-session.ps1` restarts read them) and the standing rules, under 6,000 chars; each dated
  decision, resume note and lane handoff is one line in `project_history_index.md`. `account.py --memory-index` prints
  the size (exit 1 over the cap) and `session_probe.py` shows it at every start, because a cap nobody sees drifts back.
- **Telemetry is per MACHINE.** Every account's user settings export to the one sink (`otlp_sink.py`, 127.0.0.1:4318,
  `~\.claude\telemetry`), and each `api_request` event names its account in `user.account_uuid`. A consumer that needs
  one account's spend filters on it (`budget.py`, `usage_report.py --account-uuid`). The sink answers HTTP/1.1 and keeps
  an exporter's connection open between exports, so the host holds one connection per exporting process, never a
  connect and a TIME_WAIT entry per export.
- **Coordination state is per account where it belongs to the account**: a meter reading carries its `account` field
  (section 8). The two sessions pass work through `<coord>\mailbox` with `mailbox.py` (section 15).
- **A session's lane is its account's**: `operator` or `mythos` (`mailbox.account_lane`: the config dir
  `operator-session.json` names is `operator`, any other is `mythos`). Each account runs its own branches start to
  finish (owner decision).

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

The estimate drifts from the meter between readings; each status line measurement re-anchors it. A reading refits nothing
automatically: the constants change only by an explicit edit of `model_rules.json` with its date and source (open
decision D6). **The calibration is fitted to telemetry** (input, output and cache-write tokens; cache reads excluded), not to the
subagent tokens the Workflow tool reports, which overcount about four-fold. Opus counts 1.6 M tokens per point, ratios
between families kept, Haiku priced at its own rate instead of the Opus fallback; `session_pct_per_weekly_pct` is 4.0;
`test_budget.py` section 8 pins the
fit to two readings. One interval on one account is a thin fit (the meter shows whole percents): refit whenever two readings
of one account bracket a measured spend (open decisions D6, D8).

## 13. Watching agents

The owner may want to WATCH agents work, but only at no more cost than running them in the background. So agents
keep running as Workflow subagents, and watching is a separate, read-only view that spends no tokens and can be
started and stopped at will.

### 13.1 The view (built)

- `watch_agent.py <agent-*.jsonl> [--once]` follows one subagent transcript (Workflow transcripts live under
  `<config dir>/projects/<repo key>/<session>/subagents/workflows/wf_*/`, the session's account's config dir,
  `account.py` `project_dir`). Per line: local time, the running count of model calls (one per message id), the latest
  call's context size, and each tool use's name with a 120-character summary of its input, or the first 200
  characters of assistant text. It reads only complete lines; a partial last line waits for its newline, and a missing
  file waits to appear. `--once` renders what is there and exits. Open it in a terminal tab per agent to watch.

## 15. The session mailbox (`mailbox.py`)

The owner's rule: the two attended sessions (section 2.1) "pass work to each other without me in the loop unless
needed". `<coord>\mailbox\README.md` is the protocol (kinds, processing, the wake-up watcher, the doorbell); this tool
enforces its message shape, which hand-built JSON gets wrong (a `\b` escape turns a path in `refs` into a
backspace, and unescaped backslashes make invalid JSON).
- `send` writes one whole message atomically into `to-<recipient>\` as `<yyyyMMdd-HHmmss>-<from>-<kind>-<slug>.json`;
  it refuses an unknown kind, a body over 900 characters, empty `refs`, a path ref that does not exist, any control
  character, and a `task` or a Mythos `dispatch` without the owner's approval quote or `--needs-owner`.
  `--unless-pending` sends nothing while the same kind and subject is open.
- `list`, `take` (prints the message; a malformed one is declined into `done\` with the reason, never acted on), `done`
  (adds `result` and MOVES the file, so an inbox is the open set), `watch` (returns when the inbox holds a message:
  the background watcher's body), `session` (reads or updates `operator-session.json` with the account from `account.py`).
- `from` is `mythos` or `operator` (`mailbox.PARTIES`, section 2.1).
- It is a transport of pointers, never a work register (CLAUDE.md, The register).
- **The watcher is visible everywhere a session looks.** The watcher is the only wake-up between the
  lanes, and only the session itself can arm it: it must be that session's own BACKGROUND Bash task, whose exit re-invokes
  the session, so no hook can arm it for them. `status` prints one line: this session's lane (`operator` under the config dir
  `operator-session.json` names; otherwise `mythos`), its open
  messages (count, oldest, any question, approval, task or needs_owner), and whether a `mailbox.py watch --inbox <lane>`
  process is descended from THIS session's Claude Code process (`coord.process_table`, one kernel snapshot on Windows,
  about 0.1 s; a watcher another session armed wakes that session, so it does not count). With none, the line is a ⛔
  that names the command to arm. The line is printed by `session_probe.py`, which the SessionStart hook runs at every
  start, resume, clear and compaction; by `list`; and by `done` whenever no watcher is armed. A firing `watch` prints
  the re-arm command as it exits.
- **Re-arm the watcher when it fires.** A watcher exits each time it fires, so a session that
  does not re-arm it goes deaf mid-session. `watch` fires only on messages NEW TO ITS SESSION: it records the
  ones it returned in `mailbox/delivered-<lane>-<session pid>.json`, keyed by the watching session's Claude Code process
  and pruned to the open messages. So a watcher stays armed beside a message the session has seen and cannot close yet,
  such as one waiting on the owner or a landing still running, and a second session watching the same inbox is still
  woken by every message (one record per inbox would let the first watcher to poll take it from the other). A watch
  deletes the records of sessions whose process has ended. Firing on
  any open message would make the watcher fire again at once, one turn per cycle. The
  sender sees the other side: `send` warns when the recipient's inbox already holds messages open over 30 minutes
  (`mailbox.stale`), because that peer is probably not watching.

## 16. The pipeline-scripts structure (kb/Work PB3726; owner decision)

**Why.** The owner asked "why do so many changes affect the same scripts?" and decided the structure: tests out of the
scripts, the large scripts split by job, `docs/CONFORMANCE.md` one file per determination. `DESIGN-test-build-ci.md`
§3.14.10 and section 3.17.4 point here and carry nothing of their own.

**Where the cost falls.** Parallel branches edit the scripts, so their cost is the merge conflicts and re-gates of
those branches, and those meet where the hunks meet: an in-file self-test, a god class, or a shared data table.
`docs/CONFORMANCE.md` was the largest single cost of that kind, nearly all on the whole file; the design docs cost
almost nothing, because plain git merges edits to different sections.

The three rules, each paired with a check so the next case is automatic (CLAUDE.md, How to build it 2):

1. **One job per module.** A module owns one mechanism and the one rule for it; the shared readers (a report, a gate
   record, a landing verdict, an attempt record, the conformance document's sections) live in ONE module each, and every
   caller imports that one. Each script below is a thin CLI over named library modules. The modules this section
   describes form the import DAG §16.10 declares, once, in `scripts/script_layering.py` (`LINES`, `NODES`, `SPLITS`); its
   `--self-test` reads each module's imports from its syntax tree and refuses an edge the DAG does not declare and any cycle.
2. **One case per function, one fixture world per file, no case list in a script.** §16.2.
3. **No wrapper, shim, forwarder, alias or re-export** (CLAUDE.md, How to build it 2: a rename changes every caller). A moved function is imported from its new
   module by every caller in the same landing, and the old name is gone: a split's `git grep` of the old
   `module.member` spellings over `scripts/`, `.claude/`, `tests/`, `conformance-suite/harness/`, `.github/` and `docs/`
   finds nothing outside the DEVLOG and the kb/Work history. Each split's importer list below is the floor, not the sweep:
   the change runs `rg -l "import <module>|from <module> import|<module>\." scripts .claude conformance-suite tests
   .github` and moves every hit, because a caller that reaches a name by attribute (`gate.Gate`, `pw.classify`) has no
   import line naming the moved member. A check that reads a script's text for a definition
(`self_tests.NET_KNOWN` names the files whose self-tests the discovery net must find; `self_test_arms.py`'s `DECLARED`
reads arm labels; a code comment's `path#Symbol` that the CITATIONS audit resolves) is re-pointed at the module that now
holds the text, in the same change. Such a check fails loudly when its text moves, which is why it is named here: the
change that moves the text owns the check.

### 16.1 The behavior-neutrality oracle every step uses

A step moves code and changes no behavior. What proves it, per landing, in this order:

- **The subject's own cases pass with the same set of labels.** The change lists the labels before (the first
  argument of every `expect(`/`arm(`/`check(`/`ok(` call of the old self-test, by a syntax-tree walk, not a grep) and after
  (the same walk over the case files, plus the `case_` function names), and the review compares the two lists: a label
  that disappeared is a lost case, not a refactor. `self_test_arms.py` holds the labels a design names (§16.2). The
  walk covers every function the old self-test REACHES, not only the subject's own `self_test`: a self-test that
  delegates (`doc_audits.py`'s calls `load(name).self_test()` of each `scripts/docchecks/*.py` module) has its labels in
  the delegates, so the "before" list is the union over the subject and every module whose top-level `self_test*` or
  `*_arms` function it calls. An EMPTY label set is a failure of the oracle, never a match: a subject whose walk finds no
  label (before or after) is examined by hand and the reason written in the report, because two empty sets compare
  equal while every case is lost.
- **Discovery runs the same subjects in the same places.** `python scripts/self_tests.py --list` before and after: every
  subject still found, each file with the same platform (`# SELF-TEST-PLATFORM:`), build need (`# SELF-TEST-NEEDS:`),
  clock declaration (`# SELF-TEST-CLOCK:`) and population declaration (`# SELF-TEST-POPULATION:`) as the self-test it came
  from. A header that does not travel with the cases that need it turns a Windows-only or built-only case into one that
  runs where it cannot, or never runs where it must; this comparison is what catches it.
- **No world is built per case.** The git processes of the subject's run (`GIT_TRACE2_EVENT`) grow by no more than the number of new files.
- **Every caller's own self-test passes unchanged:** `python scripts/self_tests.py` GREEN, which re-runs every self-test
  whose recorded inputs include a module that moved.
- **The tools' own runs**, for a split: one `gate.py --await` of a recorded run reads the same verdict (gate), and one
  `inert_lane.py check` and one `classify` of the last 20 merged changes' diffs give the same lanes (inert_lane). The
  pull request carries both outputs; they are the review's oracle for what a self-test cannot see, the live state.
- **The gate**: `pwsh scripts/build-local.ps1 -Priority BelowNormal` GREEN, which includes the CITATIONS audit (every
  `path#Symbol` a comment cites still resolves) and the `script_layering.py` self-test.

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
each holding one `case_<name>` function per case. A case is one scenario and its expectations: what one `expect(...)`
block of today's self-test asserts about one planted situation. A new case is a new `case_` function; a new world is a new
`test_` file; a new expectation about an existing case is an edit of that case alone. A helper used by one file is a
`_`-prefixed function of that file; one shared by several is in `fixtures.py`. A test double the tests of two subjects
share (`scripts/spec/fake_batches.py`, the fake Message Batches client of `audit_batch` and `transcribe_pdf`;
`scripts/gate_fake_host.py`, `gate.FakeHost` today, which `scripts/arch/perf_baseline.py`'s self-test also plants,
`git grep -n FakeHost -- scripts ':!scripts/gate.py'`) stays an ordinary module beside its subjects: it holds no case
and no expectation, so it is neither a test nor a fixture world, and a tool's own self-test may import it without
reaching into a `selftests/` tree (no module outside `selftests/` imports from one; the layout rule refuses it). The
step that FIRST moves such a double out of its script places it as that module, every user re-pointed in the same
landing, whichever subject converts later.

**Why a world per file and not a case per file.** The worlds are expensive (a scratch repository with a branch in every
lifecycle state, a planted gate host). A file per case would build each world once per case; a file per world builds it
once per file, as today. A case that needs a world of its own builds it in the case, from a function of `fixtures.py`.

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
world and `import selftest_cases` is `scripts/`'s. A hand run goes through the runner too: `python scripts/self_tests.py
--only <path> ...` runs the named discovered files with their headers honoured (the runner's option); a case file
run bare with no `PYTHONPATH` fails at its first import, loudly. The static readers learn the same two facts from the
same functions: `inert_lane._imports` (`source_reads._imports` after section 16.12's split) and `script_layering.py`
resolve `import selftest_cases` in a file under `selftests/` against `scripts/`, and read the call
`selftest_cases.subject(__file__)` as an import EDGE to `subject_of(rel)`. (As built: `inert_lane._imports` takes both
edges, and `script_layering.py` takes none, because it reads only the DECLARED modules' imports and a case file declares
none, so there is nothing of a case file for it to resolve; the layering of the subject's own modules is unchanged.) So
a case file's static import closure holds
its subject and everything the subject imports, as a standalone test's closure does today through its `sys.path`
insert: `inert_lane.import_closure` (the seed of `filter_population.py`'s build-needing self-test and of
`code_readers`) and the layering check keep seeing what the tests reach without a hand CODE_READS entry.

**The fixtures are self-test code to every audit that reads self-test code.** `scratch_repo.py`'s audit (THE AUDIT:
SPAWN, INIT, HELPER) reads a function as self-test scope only when its name says so, a whole
`test_*.py`, or a top-level function only self-test code refers to; a `fixtures.py` is none of these, and its functions
are called from other files. `scratch_repo.self_test_scopes` treats EVERY file under a `<root>/selftests/` tree
as whole self-test scope (the `standalone` reading, by the path, through `selftest_layout`), so a fixture that spawns
`git init` around the scratch-repository helper is refused exactly as it is in a self-test today. A planted case covers
each of the three readings: a `fixtures.py` that runs `git init` directly (the audit RED), a case
file whose closure must include its subject's imports (the closure holds them), and a case file run bare (it fails).

**The collector: `scripts/selftest_cases.py`**, the one runner inside a case file: `run(module) -> int` finds every
`case_*` function of the module, runs them in NAME order (which is also the order the file keeps them in), gives each a
fresh `Expect` (`expect(label, ok, detail="")`, the shape every self-test already uses), prints `PASS`/`FAIL` per label,
counts an exception as a FAIL of that case with its traceback, counts a case that made no expectation as a FAIL (a case
that returns early before its first `expect` passes nothing), refuses a module with no case (exit 1: an empty file is
not a pass), and ends with the
verdict line `=== <file>: PASS|FAIL (n cases, m expectations) ===` and the exit code; `subject(path)` as above. The case's
`expect` is callable as `expect(label, ok, detail)` and has `expect.equal(label, got, want)` for the comparison most
expectations are (the layout rule holds both to the cases). The scratch directories a case makes through
`scratch_repo.scratch_dir` are removed when the process ends, whatever the way out (that function's own `atexit`), so
the collector holds no cleanup list of its own. A test file
ends `if __name__ == "__main__":` with `ensure_utf8()` (the UTF-8 switch every entry point calls first) and
`sys.exit(selftest_cases.run(sys.modules[__name__]))`. No decorator, no registry, no
plug-in. Sorted order makes the insertion point of a new case its name, so two branches that add cases meet only when
their names are adjacent, where an append-point list would conflict every pair.

**How the runner finds them.** `scripts/self_tests.py`'s discovery rule (b) runs a tracked `test_*.py` bare, so a case
file is found the day it is added, and the gate's self-tests, `linux-gate.sh`'s `selftests` leg, CI's `linux-self-tests` and
`windows-self-tests` jobs and the nightly run the runner and name nothing. Reuse traces what each file reads: a
change to the subject or to `fixtures.py` re-runs every file of the subject, a change to one case file re-runs that
file, and the PASS store, the lanes' TOOLING_READS proof and the clock proof apply per file exactly as they apply to a
standalone test today, because each case file IS a standalone test to the runner. A `# SELF-TEST-PLATFORM:`,
`# SELF-TEST-NEEDS:`, `# SELF-TEST-CLOCK:` or `# SELF-TEST-POPULATION:` header applies per file, so a Windows-only world
is one file with the header while the rest of the subject still runs on Linux.

**The layout rule: `scripts/selftest_layout.py`**, which `self_tests.py` calls on every run before it runs anything, and
whose refusal is the run's RED verdict (`=== SELF-TESTS: RED — layout: … ===`), so no gate, CI job or hand run can run the
self-tests of a tree that breaks it. It refuses, over every live root:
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
  count changing; the rule is the name, so it needs no resolution of who calls it). A path in the tree and not in the set is a NEW in-file self-test, refused
  (write its cases under `selftests/`); a path in the set and not in the tree is a conversion, or a deletion, that did
  not remove its line, refused. Each conversion removes exactly its own subjects' lines in the landing that converts
  them. When the set is empty the last step deletes it and the rule becomes absolute.
  **Why a set and not a count.** The first draft held one exact integer. Two branches that each change the population
  (two conversions, or a conversion and an unrelated branch that deletes a self-tested script or adds a new module with
  its cases) then both edit that one line: git reports a conflict, or, when both wrote the same number, merges clean
  while the count is now wrong, and the second branch's merge group goes red on a count it could not have known. A set keyed one path per line makes
  each branch's edit its OWN lines: two conversions of different subjects merge with plain git, a branch that deletes a
  self-tested script removes its own line, and the rule still refuses both a new in-file self-test and a stale entry.
  This makes the next case automatic (CLAUDE.md, How to build it 2): no step, and no branch outside the campaign, needs to know what
  any other in-flight branch did to the population. Two branches meet only when they remove ADJACENT lines, a
  one-line conflict resolved by keeping both removals.

**The arms a design names.** `scripts/self_test_arms.py` (`DECLARED`) holds the labels a design requires
of a pipeline self-test, read from the script's source. For a converted subject it reads the subject's test directory
instead and requires each named arm as a `case_<name>` function (a label becomes its case name, lower-cased with every
run of non-identifier characters an underscore); the conversion step rewrites that subject's `DECLARED` entry to the case
names in the same landing. A deleted case still exits 0, which is what the arm check exists to catch.

**The `--self-test` entry points.** Each conversion deletes its subject's `--self-test` handler, its `self_test`
function and every in-file `*_arms`/`Fake*` that only the self-test used, in the same landing (CLAUDE.md, How to build it 2: no
`--self-test` that forwards to the case files survives). Every caller moves with it, and the callers are found by a
sweep that does not assume the script's name and the flag share one literal (a C# test spells them apart:
`Run("--self-test")`, `[InlineData("r2_cost.py", …)]` with `Python(script, "--self-test")`):

    rg -n -e '--self-test' -e 'AssertDeclares' -e 'SelfTestArmSource' -e 'self_test\(' tests scripts .claude docs .github conformance-suite CLAUDE.md

and each hit that names, runs or reads the converted subject is moved in the landing. A skill, brief, design doc, code
comment or C# docstring that says `python <script> --self-test` says `python scripts/self_tests.py --only <case dir>`.
CI and the gates run the runner and name no self-test, so no job changes. **Four compiler tests run or read script
self-tests** (the sweep above): `AnnexA2UndefinedListDriftTests.cs` runs `scripts/spec/extract_annex_a2.py
--self-test`; `ArchReviewFleetDriftTests.cs` runs `--self-test` of `scripts/arch/r2_subsystems.py`,
`r2_inputs.py`, `r2_collect.py`, `r2_cost.py` and `file_census_notes.py` and asserts each verdict string;
`ArchCensusDriftTests.cs` reads the arm labels of `scripts/arch/census.py` and `DerivedVerdictDriftTests.cs`
those of `scripts/spec/derive_verdict_batch.py` through `SelfTestArmSource.AssertDeclares`. The shape is the same for the rest: each subject's required arms move into `self_test_arms.DECLARED` as case names, and the C# run or
read is DELETED in the step that converts the subject — the SELF-TESTS audit runs whenever a change touches a script
(`TOOLING_ONLY`) and `self_test_arms.py` requires the named cases there, so a compiler test that shells
the same Python is a second runner of one test. The step that removes the last caller of `SelfTestArmSource.cs`
deletes it and `SelfTestArmSourceTests.cs`. **The discovery net's known list** (`self_tests.NET_KNOWN`: `orchestrator/test_alloc.py`,
`hooks/tooling_check.py`, `hooks/session_start.py`, `hooks/test_forbidden_commands.py`, `guard-population.sh`,
`selftests/gate/test_verdicts.py`, `self_tests.py`, `conformance-suite/harness/generate.py`) names files whose self-test
the net must find; the step that converts one replaces it in `NET_KNOWN` with one of its case files. The end state of the sweep above, over the whole tree: no hit names a `--self-test` of a Python file. A
**tool whose own name starts with `test_`** (`test_population.py` and `test_leg_report.py`: tools a gate or CI runs,
each with its own `--self-test`, not tests) is renamed out of the `test_` prefix by the step that converts it, every caller moved,
because once it handles no `--self-test` the runner's rule (b) would run it bare as a test. The end state: no
Python file outside `selftests/` handles `--self-test` or is named `test_*.py`; the runner's rule (a) for `.py` files is
deleted, its rule (b) for `.py` files is narrowed to `<root>/selftests/**/test_*.py`, and a `test_*.py` anywhere else is a
layout refusal, never a file that silently stops running. PowerShell and bash self-tests keep the runner's rules as they
are (§16.12).

**The standalone tests.** The 28 `test_*.py` files that are tests, and that already live beside their subjects (`test_alloc.py`,
`test_render_figure.py`, …) are self-tests outside `selftests/` and are members of `REMAINING`; each moves into its
subject's directory as case functions with its directory's batch (§16.10).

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
any other edge. A moved method whose walk finds a `self.<attr>` this table does not decide is a design change, recorded
here in the same change (CLAUDE.md, How to build it 3).

### 16.8 `docs/CONFORMANCE.md`: one file per entry, one reader, a rendered whole

**The source** is one large file, whose shape is less regular than its headings suggest
(`grep -n "^## \|^### " docs/CONFORMANCE.md`; the counts by `awk 'NR>=119&&NR<2983' docs/CONFORMANCE.md | grep -c
'^- \*\*'`, then the same with `D-` added):
- section 1 the summary, then section 2 the A.3 table and one line after it;
- section 3 the determinations: 125 top-level `- **…**` bullets before section 3.1, of which 75 open with a `D-<KEY>` and
  50 carry no key (`- **I-O status '0x' case equivalence** (E.2 item 17)`, `- **Transfer of control includes sections
  …**`); then the numbered subsections 3.1 (the A.2 undefined cases) and 3.2 (the extensions table), and 3.3 to 3.10
  with a 3.7.1 between 3.7 and 3.8 (the COBOL-85 determinations);
- section 4 the four documented-non-support facilities, then about 720 lines AFTER them ("Beyond these four whole
  facilities…", INHERITS, "The locale facility … CLAIMED WHOLE");
- section 5 the A.4 table and one line after it; section 6 maintenance;
- section 7 the A.1 register (`DOC-A.1-<item>` rows), then 70 lines after its table ("A.1 item 56 - the numeric DISPLAY
  survey"); section 8 the derivations (`DRV-<rule-id>` rows).

It took 123 of 792 landings in 14 days (§16), most of them edits of the whole file. No compiler
test reads it (every Markdown file is inert); the tests read the extract
`tests/version-matrix/conformance-register.json`, which `doc_audits.py --write-register` writes from it.

**Its readers today** (`rg -n 'CONFORMANCE' -g '*.py' scripts conformance-suite/harness`, the ones that open the file or
plant its reader): `scripts/spec/inventory_schema.py` (`REGISTER_PATH`, `register_cells`, `register_section`,
`register_section_at`, `register_determinations`: THE parser of sections 7 and 8), `scripts/docchecks/common.py`
(`CONFORMANCE`, the path every docchecks module reads through `common.text`), `scripts/docchecks/register.py` (sections
2, 5, 7, 8, the extract), `scripts/docchecks/facts.py` (section 3.2, D-RW1, section 4, the section 7 rows),
`scripts/docchecks/inventory.py` (the `#anchor`s of inventory rows), `scripts/docchecks/design.py` (`user_documents` and
`_boolean` read the whole through `common.CONFORMANCE`), `scripts/spec/audit_annex_a1.py` (section 7),
`scripts/spec/audit_derivations.py` (none: it reads section 8 through the registers' extract, never the Markdown), `scripts/spec/gen_ledger.py` (sections 2,
4 and 5, posture by heading number), `scripts/differential_fuzz.py` (the section 5 table), `scripts/spec/phase_b_batch.py`
(whole-text search for dossiers), `scripts/spec/inventory_view.py` (its self-test plants
`inventory_schema.register_determinations` to prove the view opens no Markdown), `conformance-suite/harness/generate.py`
(none: the completeness report reads section 7's keys through `Schema.register_items`, which reads the registers' extract,
never the Markdown). Data that names it: `tests/version-matrix/inventory-schema.json`
(`anchor-template` `docs/CONFORMANCE.md#{rule-id}` and `#DRV-{rule-id}`, and the anchor pattern of the
`docs/CONFORMANCE.md` key), `scripts/spec/data/cite-resolve-baseline/` (the CITATIONS audit's debt, one file per source keyed by
LINE, with entries for `docs/CONFORMANCE.md`). Its lane: `docs/**/*.md` is inert (`inert_lane.MARKDOWN_ENTRY`).

**Who names it** (`git grep -c "CONFORMANCE\.md" -- src tests scripts docs .claude conformance-suite`):
4,184 mentions in 2,327 files; 62 of them are string literals in `src/` that a user reads (`git grep -n
"\"[^\"]*CONFORMANCE\.md[^\"]*\"" -- src`: diagnostics, and the CLI's "The register is docs/CONFORMANCE.md 3.2." at
`Program.cs:160`); and the instructions that tell an agent where to WRITE a determination: CLAUDE.md (How to build it 1), the
`spec-lookup` skill and the issue template `.github/ISSUE_TEMPLATE/conformance_finding.yml` (`rg -l "CONFORMANCE\.md"
.claude CLAUDE.md PROMPT.md .github`).

**Four steps, so the readers move before the storage does and the storage is regular before it is cut.**

*Step A — the one reader — LANDED, with the corrections below.* `scripts/spec/conformance_source.py` becomes the ONE module that opens the
conformance document: `load(root) -> Conformance`, with `.section(number) -> Section` (its heading, its preamble, its
entries, its epilogue), `.rows(number) -> list[list[str]]` (a table section's rows, cells in column order, keyed by the
first cell), `.determinations -> dict[key, Determination]` (sections 3 and 3.1), `.text` (the whole, for a search).
Step A implements it over today's `docs/CONFORMANCE.md`, by moving the parsers into it (`register_cells`,
`register_section`, `register_section_at`, `register_determinations` from `inventory_schema.py`; `gen_ledger.py`'s
posture-by-heading; `differential_fuzz.py`'s section 5 table; the section and row reads of `docchecks/register.py` and
`docchecks/facts.py`; `docchecks/common.CONFORMANCE` and its readers in `docchecks/design.py`), and re-points every
reader above at it, `inventory_view.py`'s planted probe included (it plants the reader's new name). Nothing else
changes: the oracle is the readers' own outputs, byte for byte, before and after — `doc_audits.py --write-register`
writes the same extract, `audit_annex_a1.py --json`, `audit_derivations.py --check`, `gen_ledger.py --check` and
`differential_fuzz.py`'s declined-module set give the same answers, the cases of every reader pass, and `git grep -n
'CONFORMANCE.md'` over `scripts/` and `conformance-suite/harness/` finds a PATH only in `conformance_source.py`
(comments and messages may still name the document). **The lane fact, corrected in step A (the design's estimate was wrong).** The design first said `generate.py`'s
completeness report reads the register and so needs a lazy import of `conformance_source` and a CODE_READS entry. It does
not: the report asks `Schema.register_items()`, which reads the registers' EXTRACT (`inventory_schema.register_extract`), and
`inventory_schema.py` never opened the Markdown for the state rule. So `generate.py` is untouched, `conformance_source.py` is in
no compiler test's import closure, and `scripts/inert_lane.py` gains no CODE_READS entry: the entry the design asked for would
name a reader that does not exist, and the INERT LANE audit refuses a stale entry as it refuses a missing one. The one place
`inventory_schema.py` DID open the document was `DerivedSelector.register` (the `determination-prefix` arm, through
`register_determinations()` from disk); it now reads `Schema.register_leads`, the extract's `annexA1` leads, and
`register_determinations`, `register_section*`, `section7_rows*` and `derivation_rows` are deleted from it. The reader's API as built
names the §7 map `Conformance.a1_determinations()` and the typed rows `a1_rows()`, `a1_rows_at()` and `derivation_rows(number)`
beside the design's `section`, `rows` and `text`; the `determinations` property over sections 3 and 3.1 waits for step B1, which
is what keys them (50 of the 125 bullets carry no key today, so a reader of them cannot exist before it).

*Step B1 — the document made regular, in place.* Before any cut, `docs/CONFORMANCE.md` is put in the exact
shape the renderer writes, inside the one file, with the readers of step A as the oracle:
- every top-level bullet of sections 3 and 3.1 opens with a key: the 50 that carry none get a `D-<KEY>` (the subject in
  upper case, hyphenated, unique in the document; the old opening words stay as the title after the key), and the old
  title → new key table is the step's dated kb/Work file, so a reader who knew an entry by its words finds its key;
- each section's entries are in the order the renderer writes (natural key order: `DOC-A.1-9` before `DOC-A.1-10`;
  section 4's facilities keep their written order, which step B2 records as `order:`);
- text after a section's entries is classified, every block: a block that states a determination about one subject
  becomes a keyed entry of that section (the blocks of section 4's 720-line tail, each a claim about one facility or
  rule); a block that is the extended prose of one table row becomes that row's BODY, written after the table under a
  `#### <key>` heading in key order (section 7's 70 lines are the body of `DOC-A.1-56`); and a block that speaks for the
  whole section (section 2's and section 5's trailing lines) becomes the section's EPILOGUE, after a fixed marker line
  `<!-- conformance: epilogue -->`;
- every subsection is one the reader lists: 3.7.1 is a section of its own (`docs/conformance/3.7.1/` in step B2).
`conformance_source.py --check` (added here) refuses an entry with no key, a duplicate key, entries out of order, text
after a section's entries outside its row bodies or its epilogue, and a heading the reader does not list; the DOC AUDITS
run it (`docchecks/register.py`). The oracle: the readers' outputs equal step A's, compared as sets wherever an output
lists rows in document order, because the reorder may move rows (the extract's `annexA1` and `derivations` lists among
them: if `doc_audits.py --write-register` writes them in document order, this step makes it write them in key order, so
the extract is order-stable from here on and the cut cannot move it); the multiset of the document's non-blank lines before and after differs ONLY on the 50 bullet lines that gained a key
(each old line gone and its keyed line, the same text after the key, added), the `#### <key>` headings and the epilogue
markers (the diff of the two multisets is in the report, so prose that moved
is proven moved and none lost); the CITATIONS audit GREEN. The 50 new keys are new anchors; no citation names them yet.

**Step B1 as built (LANDED; what the survey above did not say).** The document had grown a section
3.11 and tables inside 3.3 to 3.11, and sections 2 and 5 had no line after their tables. `conformance_source.KINDS` names
the kind of every section that has entries: BULLETS (3, 3.1: `- **D-<KEY>`), TABLE (2, 3.2, 5, 7, 8: a row keyed by its
first cell, backticks stripped, so 3.2's `` `usage-comp-1` `` is `usage-comp-1`) and BLOCKS (4); every other numbered
section is PROSE, its whole text a preamble, a table in it included (3.3 to 3.11 stay one `index.md` each in step B2).
Section 4's entries are spelled `#### <key>` blocks in the monolith, the one keyed form a prose entry can take (27 of them:
`MCS`, `COMMIT-AND-ROLLBACK`, `VALIDATE`, `SCREEN`, `OO-OPTIONAL-ITEMS`, `LOCALE` and one per `⚖ DETERMINATION` block,
the second determination that ran on inside `OPTIONS-INITIALIZE-NUMERIC`'s blockquote split out as
`OPTIONS-INITIALIZE-HEX-LITERAL`); its two `⚠` paragraphs about the whole section (the WARNING band's witnesses, the three
modules with no item) are its epilogue. Section 3.2's tail is the body of `set-program-pointer-to-entry` and an epilogue
("What is not a row, and why"); section 7's is the body of `DOC-A.1-56`. **The layout is checked too**: `render_section`
(heading, preamble, entries, bodies, marker, epilogue, one blank line between parts) is the one layout, `check` refuses a
document that is not `render` of its own parse, and step B2's `conformance_doc.py` renders through it, so the
byte-identical cut is a property `--check` already holds. The reader's §3 map is the method `determinations()`; `shape(n)`,
`own_section(n)`, `natural_key` and `render` are the rest of the API B2 keeps. The extract writes `annexA1` and
`derivations` in natural key order whatever the document holds (`docchecks/register.build_extract`). Two things outside
the document moved with it: `audit_annex_a1.py` counts a row body's `#### DOC-A.1-<n>` heading as its row's own key, and
the CITATIONS audit reads no context across table rows (`audit_code_citations.context_of`): sorting section 7 put a row
under a neighbour that names a wrong citation, and that neighbour's prose had been excusing whichever row followed it.

*Step B2 — the storage.* The tree holds the document's sources under `docs/conformance/`, ONE mechanism for
every section: a section is a directory named by its number, holding `index.md` (frontmatter `heading:`, and for a table
section `columns:`; its body is the section's preamble prose), an optional `epilogue.md` (the text after the epilogue
marker), and, for a section that has entries, one file per entry named by the entry's key:

| Section | Directory | Entry files (key) |
|---|---|---|
| 1 summary, 6 maintenance | `docs/conformance/1/`, `docs/conformance/6/` | none: `index.md` only |
| 2 the A.3 dispositions | `docs/conformance/2/` | `A.3-<item>.md` (the item number), frontmatter `cells:` |
| 3 the determinations | `docs/conformance/3/` | `D-<KEY>.md`, frontmatter `title:`, `notes:` (the kb/Work ids); body as written |
| 3.1 the A.2 undefined cases | `docs/conformance/3.1/` | `D-<KEY>.md`, as section 3 |
| 3.2 the extensions | `docs/conformance/3.2/` | `<Id>.md`, frontmatter `cells:` |
| 3.3 to 3.10 and 3.7.1, the COBOL-85 determinations | `docs/conformance/3.3/` … `3.10/`, `3.7.1/` | none: `index.md` only (each is one prose section) |
| 4 the documented-non-support facilities | `docs/conformance/4/` | `<key>.md` (MCS, commit-and-rollback, VALIDATE, screen, and the keyed blocks of B1), frontmatter `order:` |
| 5 the A.4 dispositions | `docs/conformance/5/` | `A.4-<n>.md`, frontmatter `cells:` |
| 7 the A.1 register | `docs/conformance/7/` | `DOC-A.1-<item>.md`, frontmatter `cells:`; a body when the row has one |
| 8 the derivations | `docs/conformance/8/` | `DRV-<rule-id>.md`, frontmatter `cells:`; a body when the row has one |
| 9 the COBOL-85 conformance statement | `docs/conformance/9/` | none: `index.md` only, frontmatter `generated: "conformance_1985"` |
| 9.1 the rules the COBOL-85 claim does not support | `docs/conformance/9.1/` | `<rule-id>.md`, frontmatter `cells:` |
| 9.2, 9.3 the COBOL-85 hardware components and character set | `docs/conformance/9.2/`, `9.3/` | none: `index.md` only |

A section may be partly COMPUTED: an index whose frontmatter names a generator of
`conformance_source.GENERATORS` (`generated:`) has the text the generator computes from tracked data appended to its
preamble in the rendered whole (the view, the package's copy, `problems`), and the generator's findings are the sources'
findings, so `conformance_doc.py --check` fails when the computed part and the hand-written parts it holds to disagree. A reader's `load` takes the frame alone: the computed text holds no register row,
determination or key, and computing it reads the inventory view, whose state rule reads the registers, so a reader that
computed it would pay for the view on every load and could reach the view computed from the document. Section 9 is
the one such section: `scripts/spec/conformance_1985.py` computes the COBOL-85 claim from the 1985 inventory and holds
section 9.1's rows to the rules the claim does not support, both ways (DESIGN-spec-conformance-review.md section 10.2,
slice 6). A computed text is never committed, so it cannot go stale and two landings never collide on it.

Every keyed entry is its own file, so two landings that add or edit different determinations or rows touch different
files and plain git merges them (PB5110's rule, which supersedes the keyed-table driver this section first planned for
sections 7 and 8; `RegistryShapeDriftTests`'s one-entry-per-file rule gains these directories). A NEW determination is a
`D-<KEY>` file; a new numbered subsection of section 3 is a new `docs/conformance/3.<n>/`, and two branches that pick
the same number fail `--check` in the merge group (one is renumbered), which is why the design prefers a
keyed determination to a new numbered one. `conformance_source.py` reads the directories (step B2 replaces step A's parser with this reader and keeps
the API), and **`scripts/spec/conformance_doc.py`** renders the whole: the sections in number order, each heading,
preamble, its entries in key order (section 4 by `order:`), a table section as a Markdown table with `columns:` as its
header followed by its rows' bodies under `#### <key>`, then the epilogue. `--check` renders in memory and refuses a
malformed frontmatter, a duplicate key, a key that is not its file's name, a duplicate section number, and a row whose
cell count is not its `columns:` count. The first draft's generated index at the top of section 3 is dropped: the
monolith never had one, so the byte-identical oracle could not prove it, and it would be a second copy of every title.

**The rendered whole is a VIEW, not tracked.** `docs/CONFORMANCE.md` becomes one row of `scripts/rendered_views.py`
`VIEWS` (`View("conformance", "docs/CONFORMANCE.md", _py("scripts/spec/conformance_doc.py", "--out", "{out}"),
_py("scripts/spec/conformance_doc.py", "--check"))`), gitignored, rendered by the session probe with the other light
views. A gitignored file can swallow an edit with no `git status` line, so step B2 closes every path that leads a
person or an agent to edit or trust the view:
- **The stamp.** `rendered_views.py` writes, as the first line of every in-tree FILE view it renders, `<!-- GENERATED
  by <generator> from <sources>; body sha256 <digest>. Do not edit: edit the sources and run python
  scripts/rendered_views.py <name>. -->` (for this view the sources are `docs/conformance/`, and the line says so). The
  stamp is the registry's, not each generator's, so every view has it (`DRIFT_RULES.md` and `DIAGNOSTICS.md` too).
- **The guard: rule (e), NOT EDITED.** `rendered_views.py --check` (a gate audit and CI's `audits` job) is RED when a
  file at an in-tree view's path has no stamp, or a body whose digest is not the stamp's: a hand edit, named with the
  remedy (carry the change into the source file it belongs to, then re-render). A render refuses to overwrite such a
  file, so a re-render cannot lose the edit either. A view that is merely STALE (its sources changed since it was
  rendered, its body untouched) is not RED: nothing is lost, and the next render replaces it. Decided against the
  stricter "RED unless it is the current render": after every pull it turns a gate red on a file nobody touched, and
  the reflex it trains (re-render to clear it) is the one that would overwrite an edit. "ABSENT IS NEVER STALE" stays.
- **Every instruction that names a place to write a determination** points at `docs/conformance/` in the same
  landing: CLAUDE.md (How to build it 1), the `spec-lookup` skill, the issue template,
  `docs/DOC_INDEX.md`, `docs/REARCHITECTURE_PLAN.md`'s section on the conformance documentation and
  `DESIGN-test-build-ci.md` section 3.17.4. The step re-runs the sweep above and the imperative one, `rg -n -i
  "(add|record|write|document|carr)[a-z]* .{0,60}CONFORMANCE\.md" .claude CLAUDE.md PROMPT.md .github docs`, and moves
  every instruction it finds.
- **Links and citations are two things.** A Markdown LINK GitHub resolves in the tree (`[docs/CONFORMANCE.md]
  (docs/CONFORMANCE.md)`) would be a dead link, so every link moves to `docs/conformance/` (README.md lines 10, 145, 191
  and 224; the seven `docs/manual/` pages, `rg -l CONFORMANCE.md README.md docs/manual`), whose `README.md` (static,
  hand-written: what the directory is, how to render the whole, one line per section) GitHub shows as the directory's
  page. A text CITATION (`docs/CONFORMANCE.md §3 D-SWK`, `CONFORMANCE.md#DRV-GR-14.9.5.4-11`) names the conformance
  statement by section and anchor and does not move (below), in the manual as everywhere.
- **The 62 product strings keep naming `docs/CONFORMANCE.md`**, and what they name is decided: the PUBLISHED conformance
  statement, the user documentation §2023:4.2.16 requires "by specification in at least one form of documentation", which is the rendered view in every checkout and is
  rendered into the NuGet package and the documentation build at pack time, so a user
  who reads a diagnostic finds the file in what they installed. No diagnostic, golden or CLI text changes.

**The counter-argument, and why it was not taken.** The adversarial review argued for keeping the render
TRACKED: it is the product's conformance statement, what an auditor or a user reads on GitHub; 4,184 citations, 62
compiler and CLI strings and CLAUDE.md name the path; `git log` and `blame` of a determination stay readable at one path;
and a hand edit to a tracked render shows in `git status` and fails the generator's `--check`, where a gitignored one is
lost silently. Not taken, because a tracked render that every determination landing regenerates IS the collision this
step removes: each such branch's diff carries the whole file again (137 of the 161 holds in 14 days were on the whole
file), and two renders that git merges line by line differ from the render of the merged sources, so the merge group
bounces on a file no one edited (rendered_views rule (a), DESIGN-test-build-ci.md section 3.17.4, and the DEVLOG and
`DIAGNOSTICS.md` precedent). The losses it names are each closed another way: the silent edit by the stamp and rule (e);
the reader on GitHub by `docs/conformance/README.md` and the published statement in the package; the strings by
the decision above; history by `git log --follow` across the migration commit, which names each entry's origin.

**Citations do not move, and are checked.** About 4,200 mentions name the document by section and anchor
(`docs/CONFORMANCE.md §3 D-SWK`, `docs/CONFORMANCE.md#DRV-GR-14.9.5.4-11`, `#DOC-A.1-n`). The renderer fixes the section
numbers and makes every key an anchor, so each still names exactly one place. A sweep of them would touch 2,327 files
and meet every branch in flight; it is not made. Step B2 adds an arm to the CITATIONS audit (`audit_code_citations.py`,
the one citation population and its one exemption, `citation.EXAMPLE_MARKER`): every `CONFORMANCE.md §N` and
`CONFORMANCE.md#ANCHOR` in the files it reads resolves to a section or a key of `conformance_source.load`. Its scope is <!-- citation-audit: example -->
the audit's, so the inventory records and the case tables under `tests/version-matrix/` and `tests/doc-facts/` (whose
`derivation` and `code-location` anchors the inventory audit, `docchecks/inventory.py`, resolves, and whose planted bad
anchors such as `derivation-parity-cases.json`'s `#DRV-GR-14.9.5.4-77` are that audit's cases) are not its population.
**It is red today, so the step burns the debt down before the arm turns on**, in a commit of its own ahead of the one
that adds the arm: the citations of a section the document does not have, each a misattribution of the standard's
clause (the spelling `CONFORMANCE.md §` followed by the standard's `4.2.16`, 11 in source, docs and tests; a section
`7.3`, 4; `#4.2.16`, `#7`, `#A.4.2`, `#A.4.9`) are
rewritten to what each means (`§2023:4.2.16`, or the document's section or key the sentence is about), the planted
fixtures in code files the audit reads (`#DOC-A.1-999`, `#ANCHOR`, `#DOC-A.1-n` in self-tests and docstrings) carry the
marker, and the arm then turns on GREEN with no baseline. The runtime string at `CobolNum.cs:334` is one of the 11: its
text changes, and the step re-blesses any golden that prints it. The inventory's computed `derivation` and
`code-location` anchors are unchanged.

**The migration** is one script, `scripts/spec/conformance_migrate.py`, run once by step B2's landing and deleted by it
(the `devlog_migrate.py` shape): it cuts the normalised monolith into `docs/conformance/`, and the proof is
`conformance_doc.py --out` rendering byte-identical to the normalised file, the stamp line aside (the implementer commits
the empty diff). The same landing re-keys `cite-resolve-baseline.json`'s entries from `docs/CONFORMANCE.md:<line>` to
the source file and line the migration moved each citation to (the multiset of citation and failure kind unchanged;
`audit_code_citations.py --check` GREEN), updates `inventory-schema.json`'s anchor pattern only if a key spelling changed
(it should not: B1 fixed the keys), and moves every instruction and link listed above.

**Step B2 as built, commits 1 and 2 (where the table above was wrong).** The storage is the
table's with four corrections. (1) A determination's file is the bullet AS WRITTEN with no frontmatter: a `title:` would
be a second copy of the bullet's own opening words, and `notes:` a second copy of the kb/Work ids its text already names.
(2) Frontmatter values are JSON, one `<name>: <value>` a line (`conformance_source.frontmatter`): a heading's quotes and a
cell's pipes need no escaping of their own, every value is also YAML, and a malformed line is a finding naming the file.
A table row's file holds `cells:` and, for a row with extended prose, that prose as its body; a table's separator is
always `|---|`, so `columns:` is the whole head. (3) The text before section 1 is `docs/conformance/head.md`, and a key
with an en dash (an A.3 range, `28–30`) is stored as `28-30.md` (`conformance_source.file_name`), so every tracked path
stays ASCII. (4) The one-entry-per-file rule is NOT a `RegistryShapeDriftTests` case: a compiler test that opened these
Markdown files would make them test inputs, which is forbidden; `conformance_doc.py --check` (a DOC AUDITS check
through `conformance_source.problems`, and `rendered_views.py --check`'s rule (d)) refuses a key that is not its file's
name, a row whose cells are not its columns, a malformed frontmatter, two blocks of one `order:`, an entry file in a prose
section and a stray file or directory. `load(root)` renders the sources (`read_sources`) and parses the result, so every
reader's API is unchanged and the reader is still the one module that opens the document's storage. The migration read
the B1 monolith from `HEAD` (the working tree's copy is the stamped view by then), cut it into 514 files, proved the
render byte-identical (1,363,844 bytes) and was deleted in the next commit. The stamp is `rendered_views.stamp_line`
(the generator, `View.sources`, the body's sha256, the remedy) on every in-tree FILE view (`View.stamped`), and rule (e)
is `rendered_views.edited`. A host checkout that holds an UNSTAMPED render from before this step (`docs/DRIFT_RULES.md`,
`docs/DIAGNOSTICS.md`) is RED under rule (e) once: delete the file and render it again. The CITATIONS audit's
`cite-resolve-baseline.json` was re-keyed in commit 2, not 3 (the cut moved the 40 citations, and the audit is RED
until they are re-keyed), and its BARE check reads a source file's own sections as the statement's directories
(`audit_code_citations.conformance_sections`).

**Step B2 as built, commit 3.** The instructions that name a place to write a determination point at
`docs/conformance/` (CLAUDE.md, `spec-lookup`, the issue template, `DOC_INDEX.md`, the plan's section 15 exit
criterion and `DESIGN-test-build-ci.md` section 3.17.4); README.md's three links and its tree listing name the directory.
The imperative sweep's other hits are citations of the statement (`documented in docs/CONFORMANCE.md §7`), which do not
move, and `session_probe.py` renders the view at every
session start. The conformance arm is `audit_code_citations.conformance_findings` (kind `CONFORMANCE`, over PHANTOM's
population, against `conformance_sections` and `Conformance.keys`), GREEN with no baseline. Two decisions the burn-down
left to it: an anchor followed at once by `<` or `{` is a TEMPLATE (`#DOC-A.1-<n>`), never a citation (the anchor is
matched possessively, so the template is not read as its prefix), and a kb/Work note's body is not its population
(CLAUDE.md, The register: a filed note's prose is its owner's history, as the DEVLOG is).

*Step C — the published statement.* The package and the documentation build carry the rendered
`docs/CONFORMANCE.md`: a pack-time MSBuild target in `Directory.Build.props` runs `conformance_doc.py --out` into the
intermediate directory and packs it at `docs/CONFORMANCE.md` beside `LICENSE` (the one `Pack="true"` item today), and
the manual's build renders it beside the manual. Oracle: `dotnet pack` of the tool package holds the file, byte-identical
to the checkout's render (stamp aside), and `conformance_doc.py --check` GREEN. Publishing the package stays the
owner's (CLAUDE.md, Ownership).

**Step C as built (LANDED; where the step above was wrong).** The target is
`CobolPackConformanceStatement` in `Directory.Build.props`, joined to NuGet's own extension point
`TargetsForTfmSpecificContentInPackage`, so it runs only inside a pack and adds the render as a `TfmSpecificPackageFile`
at `docs/CONFORMANCE.md`; it renders UNSTAMPED (the stamp's remedy names a checkout's command, which a package user has
not got). Every packable project carries it, as every one carries `LICENSE`, so the library packages hold the statement
the tool's messages name too. There is no tool package by that name yet: the CLI packs as `cobol` (no `PackageId` or
`PackAsTool` is set), so the oracle ran on it and on `WiseOwl.Cobol.Runtime`: both hold `docs/CONFORMANCE.md` whose
sha256 is the checkout view's stamped body digest, and a planted malformed entry file fails the pack with
`conformance_doc.py`'s refusal (MSB3073). **There is no manual build**: `docs/manual/` is hand-written Markdown that no
script or workflow builds, so the half of the step that renders the statement beside the manual has nothing to join; the
manual's index says the packages carry the statement, and whichever change adds the manual's publication renders it
there through the same `conformance_doc.py --out`.

### 16.9 `PublicAPI.Unshipped.txt`: one order, one module, no driver

The public-API baselines have no custom merge driver (owner decision, kb/Work PB5110: "No custom merge
drivers are required"): the file merges by plain git. Plain git keeps a symbol twice when two branches add it at
different places, and RS0025 fails the Release build on one, so a symbol listed twice is caught by the Release build
(CI's merge group builds Release) and, earlier, by `public_api_baselines.py --check`.

**What costs:** many landings change `src/WiseOwl.Cobol.Runtime/PublicAPI.Unshipped.txt`, and the file is in no order, so a
branch appends its symbols at the end and any two branches that add symbols meet at the same lines. **Decision: the
Unshipped baselines keep ONE order** — the `#nullable enable` header, then the lines in ordinal order (`#` 0x23 and
`*REMOVED*`'s `*` 0x2A sort before every symbol, so one ordinal sort of the whole file keeps the header first) — so two branches that add different symbols insert them at different places and plain git
merges them, two that add the same symbol make the same edit and merge clean, and an ordered file cannot hold a duplicate. **`scripts/public_api_baselines.py`** becomes the one module of the baselines' rules:
`SYMBOL_BASELINE`, `is_symbol_baseline`, `baseline_texts`, `baseline_duplicates`, `baseline_stops` (the duplicate
rule over a branch's tree) and `order_problems` (an Unshipped baseline out of order), with `--check` (the tree's
baselines: duplicates and order) and `--write` (puts each Unshipped baseline in order: the one fixer). `--check` is run
by hand; it is no gate audit and no CI step. Its cases are case files under `scripts/selftests/public_api_baselines/`. **The order is
the audit's, not the analyzer's**: whatever order the RS0016 code fix ("Add to public API") inserts a line in, the
audit is the authority and `--write` is the fixer, so the design does not depend on the code fix's behavior and nothing
about it is left to confirm. `PublicAPI.Shipped.txt` keeps its
order: it feeds the runtime ABI pin's `runtime-hash` line by line (`scripts/abi_pin.py`), and it changes only at a
release. Oracle: the Unshipped file's line multiset unchanged by the one-time `--write`; the solution builds with no
RS0016, RS0017 or RS0025; the module's cases GREEN.

### 16.10 The import DAG

The import DAG the splits created, which `script_layering.py` holds (its `LINES`, `NODES` and `SPLITS` are the one
declaration; an arrow is "imports", a module imports only what is to its left on a line it stands on, a comma joins one
tier whose modules never import each other, every module of `scripts/orchestrator/` may import the gate's modules of
`scripts/`, and a module not drawn here is not constrained). A change that splits a module declares its line in the same
change; where the code forces a different arrow, the design follows the code and records why:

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
`toolchain_audit.py`, `spec/work.py` and `linux-gate.sh`. The importer most likely missed by a future move is the one
that reads `inert_lane.CLASSIFICATION` through an attribute after `import inert_lane`; grep `inert_lane\.` as well as
the import lines.

## 17. Pointers

### 17.7 The gate's audits alone

Moved: DESIGN-landing-pipeline.md section 5.2 (`gate.py --audits-only`).
