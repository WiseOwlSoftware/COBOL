# PB6643: hole 2 is fixed at the gate. A non-observation on a saturated host is the host's processor time (2026-12-03)

This addendum comes from account 2's operator, on branch `pb6643-starved-nonobs-host`.

**Hole 2 of this note ("a HARNESS NON-OBSERVATION is not a verdict") is fixed where host failures are classified.** The
train lane was not the right place for it. `scripts/host_resources.py` `SIGNATURES` is the one table both the gate
verdict and the merge-group classifier read. It gains a primary row, `starved-child`, with resource `cpu`: a harness
non-observation whose BOTH attempts ran on a host at least 90 % busy. When a gate's only red is such a case:

- the gate prints `NOT RUN [host-exhausted]`, naming processor time;
- the train lane takes its `no_verdict` path: one re-gate of only what did not pass, then a hold, with no member blamed;
- the landing lane classes a merge-group red of that kind as INFRA.

A non-observation on a host with processors to spare matches no row and stays a test red, so a real hang is never
hidden. A secondary symptom now counts only beside a primary of its own KIND (`RESOURCE_KIND`). Saturated processors kill
no process before it writes, so in a CPU-starved run an empty output stays a test red.

**Measured on the records.** Re-judging every train run still on disk (`scratchpad/rejudge.py`), only train 20261203T190533Z
changes. Its AnalyzerBuildsOnce becomes unjudged (cpu). Its second red, `Observe_ReportsATimeoutWithoutThrowing`
(`Actual: SurvivedKill`, an assertion, not a non-observation) stays genuine, and that red is kb/Work PB6707's. Every other
train run on disk judges as before.

**Still open: hole 1.** A subset red on a case the train did not fail is still taken as the train's failure reproduced.
