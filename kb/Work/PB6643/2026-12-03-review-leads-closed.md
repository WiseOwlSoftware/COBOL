# PB6643: the round-1 review leads of merge d1a3b8a791 are closed (2026-12-03, account 2's operator)

These are the two non-blocking leads from the review of `pb6643-starved-nonobs-host` (lane-review-...-r1-432):

- **R1-1. The C# texts now bind the row.** The starved-child pattern matches text written by two files:
  `tests/_shared/ProcessObserver.cs` (the non-observation header, its `attempt1:`/`attempt2:` lines and the killed
  attempt's `{used}; {host}; {flush}` detail) and `tests/_shared/HostLoad.cs` (`host: N logical processor(s), X % busy
  across the attempt`). host_resources case_08 renders the message from those files' own templates. The rendered text
  at 100 % busy is the row's, and at 41 % busy it matches no row. Both files are declared in TOOLING_READS
  (`scripts/lane_classification.py`), so a change to either runs the self-test in the gate.
- **R1-2. gate_verdict's `host-exhausted` cause now names processor time,** and it points to
  `host_resources.wait_hint` instead of the commit-only hint.

Hole 1 is still open.
