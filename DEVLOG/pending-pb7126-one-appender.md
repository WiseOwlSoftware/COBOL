## Every file that more than one writer appends to opens through the one opener: concurrent journal and telemetry records are no longer lost on Windows (PB7126)

PB7122 fixed a log that a runner shares with its children; its sibling sweep measured the same mechanism between plain
appenders. On Windows the C runtime's append (`open(path, "a")`, `os.O_APPEND`) is a seek to the end and then a write,
two calls that are atomic neither across processes nor across descriptors, so two writers that both seek before either
writes put their records at one offset and the later overwrites the earlier. The note's probes on this host: four
processes appending 41-byte records through `ab` kept 22,945 of 80,000 records, and eight threads appending as the
telemetry sink's request threads do kept 10,050 of 24,000.

`detached.open_shared_text` joins `detached.open_shared_log` as the one opener: the same append-only handle under a UTF-8
writer with LF line ends. Every append of the live tools now goes through one of the two, and a record is handed over in
one `write` call. An AST sweep over every tracked Python file found 15 appends in 14 files on the base, four of them
unlisted in the note: the landing lane's bounce journal (`land_lane._append`), the lease and hand journals
(`worktree_lease.journal`), the gate slots' wait ledger (`gate_slot._record_wait`, an `os.open` with `O_APPEND`) and
`fuzz_pair`'s result file. By directory: `scripts/orchestrator` 8 appends in 7 files, `scripts/` top level 5,
`scripts/telemetry` 1 (the sink, whose day file `budget.py` estimates the quota from, so a lost record under-read it),
`scripts/arch` 1.

The sweep is the drift check: `scripts/selftests/_tree/one_opener/test_no_plain_append.py` fails on any call that opens
a file for appending any other way (`open`, `io.open`, `codecs.open`, `Path.open`, `os.fdopen` and `io.FileIO` with an
`a` mode, `os.open` with `O_APPEND`, a logging file handler, a mode it cannot read) unless its table names the append
with a reason: the opener itself and its self-test's plain control, a CI step's `$GITHUB_OUTPUT` and
`$GITHUB_STEP_SUMMARY`, the scratch fixture's git configuration and a fake host's one planted line. A table entry that
matches no append is a finding too. Run over the base's sources it reports the 15 appends; over this branch none.

Evidence, this host (Windows 11, Python 3.15). `detached.py --self-test` arm 9: through the opener four processes kept
10,000 of 10,000 records, and eight threads kept 3,200 of 3,200 (41 bytes) and 800 of 800 (20,000 bytes); through the
plain append, the control, 3,696 of 10,000, 1,318 of 3,200 and 363 of 800. On Linux (WSL2) the control keeps every
record, as the kernel's `O_APPEND` does, and the arm asserts that. `otlp_sink/test_concurrent_posts.py`: eight clients
post 1,200 exports at the sink's handler, 1,200 records whole; the same test over the base's `otlp_sink.py` kept 1,177,
1,197 and 1,193 in three runs.

What is left: the PowerShell `Add-Content` appends of `orchestrate.ps1` and `fuzz_night.ps1` are outside a Python sweep
and each file is written by one process; the records the base lost are gone.
