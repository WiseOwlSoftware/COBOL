## Entry 4778 — 2026-12-14 22:07 PST — PB7191: the telemetry sink keeps an exporter's connection open

The concurrent-posts self-test of `scripts/telemetry/otlp_sink.py` went RED once in a gate on a busy host: one of 1,200
loopback connects timed out (WinError 10060). The sink answered HTTP/1.0, so it closed every connection after its
answer and the test opened a fresh connection per export; the host kept a TIME_WAIT entry for each one. Under 960 runs,
48 at once beside 32 busy loops, the old tree went RED 2 times (WinError 10055 on a connect) with 351,281 loopback
TIME_WAIT entries on the host; the single 10060 did not recur, and a connect probe showed a SYN into a sink-held
TIME_WAIT is accepted here, so that is not its cause.

The sink now answers HTTP/1.1 with a Content-Length, so an exporter keeps one connection across its exports, as Claude
Code's does. The test keeps one connection per client and asserts the sink accepted exactly 8 connections for 1,200
exports; over the old sink that assertion is RED (got 1200). The same stress after the fix: 0 RED of 960, in 95 s
instead of 562 s. The plugin's copy of the sink in `tools/claude-skills` answers HTTP/1.0 the same way and is left to
that repository (kb/Work PB7191's built note).

The first gate of this branch went RED on another self-test, `test_job_lease.py` case_080 (kb/Work PB7193): its stub
agent lived a fixed 0.5 s, and when the job runner's setup before its first poll outlasted that, the runner never beat
the lease and the case read no heartbeat. A replay that slows the runner's setup by 2 s reproduces the gate's tuple.
The stub now runs until its lease's heartbeat file exists, and the replay passes at 0, 2 and 5 s.

