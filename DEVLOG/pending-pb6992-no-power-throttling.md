## PB6992: no process of a gate runs power-throttled

Tooling review change 4 (bring the gate under its limit), first landing. An inert-lane gate's audit phase took 3,283.6 s:
`audit_code_citations.py` ran an hour on about 110 s of CPU at 2 % machine load, 2 m 19 s standalone. The coordinator's
reading of that process: 0.18 CPU-s a second at BelowNormal, 0.99 with the EXECUTION_SPEED opt-out. PB6986's own gate went
RED `SELF-TESTS HANG` on `guard-verify.sh` (4 m 0 s standalone).

**Re-probe.** A busy Python child for 5 s: BelowNormal 0.07 CPU-s/s, opted out 0.99; Normal 0.45 against 0.99; the
grandchild of an opted-out child 0.0, reporting no opt-out. Windows 11's EcoQoS throttles a background session's processes
at any priority, and the opt-out is per process.

**Fix.** `process_job.py`: a ProcessJob's root opts out before it resumes; one sweep thread opts out each later member of
every held job; `unthrottle_tree()` puts the caller in a Job object that limits nothing and watches it. `gate.py` calls it
first (`--run`, `--audits-only`). A refusal is said. BelowNormal priority stays. DESIGN-test-build-ci.md, the
process-tree paragraph of the self-test section.

**Proof.** `process_job.py --self-test` GREEN (root, grandchild, `unthrottle_tree`, a control child that reports throttling
allowed), RED in 4 arms with the opt-out and the sweep stubbed out. `gate.py --audits-only` on one tree, back to back:
281.7 s throttled, 81.3 s opted out, the same 40 audits GREEN.
