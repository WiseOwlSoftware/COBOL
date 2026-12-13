## Entry 4746 — 2026-12-13 04:12 PST — A log a process shares with its children is opened with the OS's own append: a detached runner's lines no longer overwrite the head of its log (PB7122)

The landing logs of attempts 001657, 001658 and 001666 began with the runner's own end lines, then a fragment cut
mid-line, and only then `enqueue.py land`'s output: the head of every landing log was lost, and the lanes read those
logs (a refused train's evidence is the refusing check's lines). On Windows the C runtime's `ab` append is a seek to the
end before each write of its own descriptor. `detached._launch` opened the log `ab` and handed the handle to the runner
as stdout; an inherited handle carries no descriptor, so the runner's prints wrote at that handle's own file pointer,
offset 0, over what its child wrote through the runner's second `ab` open of the log.

`detached.open_shared_log` is now the one opener of a log a process shares with its children: on Windows a `CreateFileW`
handle whose only write access is `FILE_APPEND_DATA` (the system places every write at the end, through any handle to
it, inherited or not), on POSIX `O_APPEND`. The launcher, `land_lane.run_attempt`, `review_lane.run_agent` and
`run_probe.py`'s `stderr.txt` open through it, and DESIGN-orchestrator-loop.md section 4.9 states the rule.

Evidence. A scratch probe measured the handle's granted access, 0x100084 (SYNCHRONIZE, FILE_READ_ATTRIBUTES,
FILE_APPEND_DATA), and every write through two opens and their inheriting children landing at the end. `detached.py
--self-test` case 6a (the probe: a runner prints after its child's two lines) failed on the base with the runner's line
at offset 0. Case 6b (the runner prints between its child's lines) failed on the base, and still failed with only the
launcher fixed: the child's second line erased the runner's, so the runners' own opens append too. In
`test_detached_runner.py`, case_004 replays attempt 001666 through the lane's real detached launch. On the base its log
read `['land lane: attempt … ended exit 6: NO ENTRY — …', 'st (the landing gates nothing)', '=== ENQUEUE: NO ENTRY — …
===']`. All of these pass now, and the nine self-tests over the changed code are GREEN.

The sibling sweep found a second trigger, filed as PB7126: two appenders through the C runtime's append overwrite each
other. Four processes appending through `ab` kept 22,945 of 80,000 records, and eight threads appending as the telemetry
sink does kept 10,050 of 24,000. Through the opener, every record was kept.

