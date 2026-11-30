# PB6401 addendum 2026-11-30: a red self-test blames nobody; the landing's code-read check is a gate audit

**Finding (lane-review-train-20261129T044350Z-b2-r1-301, R1-1).** `train.audit_offenders` blamed every member whose changed
path appeared on a non-GREEN line of a red audit block. A red self-test's line (`self_tests.py` `_report`) carries
`re-run: N input(s) changed since the newest PASS — a, b, c`, and its output carries a traceback. So a member that only
changed a shared input of the failing self-test was turned SPLIT, though nothing it did was at fault.

**Fix (wave 20262216 group C).**
- `gate_audits.TEST_RUNS = ("SELF-TESTS",)` names the audits whose red is a failed test rather than a finding that names
  its cause.
- `audit_offenders` attributes nothing from those audits and leaves the red to the gate and its bisection.
- The matcher is now `train.path_offenders`, shared with `train.refuse` (see PB6501's addendum of the same day).

Test: `scripts/selftests/orchestrator/train/test_train.py` case 135. It runs the real `Host.audits` printer over a red
self-test whose line names every member's path, and expects no offender. A checker's red in the same run still names its
member. Mutation: with the skip removed, the case fails and names all three members.

**The addendum of 2026-11-29 (landing checks in the audits).**
- Of `enqueue.CHECKS`, three were already gate audits: `work.py check`, `rename_diagnostic_prefix.py --check` and
  `rename_retired_names.py --check`.
- `code_read_landing.py` is now a gate audit too: `CODE READ LANDING`, listed in `gate_audits.BASE_SCOPED`. The gate
  hands it `--base <the gate's base>`; with no base it falls back to its own default, origin/main. It takes 10 s on this
  tree.
- `devlog.py check` stays a landing check only, because it refuses a pending entry (`gate_audits.CI_AUDITS_ELSEWHERE`).
- `landing_check.py` reads the other in-flight branches, not this branch, so it is not an audit either.

As a result, the `gate.py --audits-only` run that READY requires, and a train's pre-check, both meet a code-read refusal
before any gate runs.

**Sites:** `scripts/gate_audits.py#AUDITS`, `scripts/gate_audits.py#BASE_SCOPED`, `scripts/gate_audits.py#TEST_RUNS`,
`scripts/gate_host.py#gate_form`, `scripts/orchestrator/train.py#audit_offenders`, `scripts/orchestrator/train.py#path_offenders`,
`docs/rearchitecture/DESIGN-orchestrator-loop.md` (section 17.7), `scripts/selftests/gate/test_driver.py`,
`scripts/selftests/orchestrator/train/test_train.py`
