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
or a shared data table. So a module owns one mechanism and its one rule; a moved function is imported from its new
module by every caller (no re-export); a script's tests live outside it, one case per function; and
`docs/CONFORMANCE.md` is stored as one file per entry (§16.8). Two branches that change different things then edit
different lines or files, and plain git merges them.

### 16.2 Tests out of the scripts: the case layout

**Where a test lives.** The tests of a script `<root>/<path>/<name>.<ext>`, for each live-tools root `live_tools.ROOTS`
(`scripts/`, `.claude/`, `conformance-suite/harness/`), live in the directory `<root>/selftests/<path>/<name>/`
(`scripts/spec/work.py` → `scripts/selftests/spec/work/`). `scripts/selftest_layout.py` `subject_of` is the one function
of that rule; no table maps a test to its subject. A test whose subject is no file under a root lives in
`<root>/selftests/_tree/<name>/`.

**What a case file is.** A `test_*.py` there defines `case_*` functions and ends in `selftest_cases.run(...)`;
`selftest_cases.subject(__file__)` loads the script under test by the path rule, and `scratch_repo` is the one fixture
for a git repository a case builds. A case file runs by hand, `PYTHONPATH=scripts python <case file>`; a script that
still handles `--self-test` runs as `python <script> --self-test`. No gate or CI job runs them: they are the tools' own
tests, run when a tool changes.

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

## 17. Pointers

### 17.7 The gate's audits alone

Moved: DESIGN-landing-pipeline.md section 5.2 (`gate.py --audits-only`).
