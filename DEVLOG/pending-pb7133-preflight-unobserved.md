## The preflight reads its failed cases by the population's table: a starved or unobserved preflight is NOT RUN, not RED

Gate run 000002-20261213T180817Z of `w20262477c-pins` at 520392e883 ended `RED — PREFLIGHT RED: RepoDrift … a derived or
pinned file is stale; the whole population did NOT run` after a 1,670.6 s preflight. Its four failed cases were harness
non-observations of the drift stage (`ArchReviewFleetDriftTests`, `TrackedTreeScopeDriftTests`): each child killed at its
120 s limit in both attempts, the host 100 % busy across each. No test judged the tree; the population's verdict reads the
same four as UNJUDGED (host), `NOT RUN [host-exhausted]`. `gate_legs.read_preflight` was a classifier of its own that
called every failed case red (kb/Work PB7133).

The table of DESIGN-landing-pipeline.md section 3.1 now has one implementation, `gate_verdict.classed`, over the run's one
judgement of its red hosts (`gate_legs.host_judgement`, moved out of `gate.py`); the population's verdict and the
preflight's reader both go through it, and `UNOBSERVED_MARK` lives beside it. A preflight with no FAILED case and an
unjudged one ends the gate at the preflight through `Gate._lost`, `NOT RUN [host-exhausted]` or `NOT RUN [unobserved]`
(exit 2), its cases recorded so the next gate of the tree runs only what this one did not pass, and `RED — UNJUDGED
TWICE` when one is unobserved again. `Gate._lost` reads the red hosts through `Gate._judged_reds`, the verdict's own
reader, so a red beside the loss (an exclusive stage's test red, an audit's or the corpus's reason) is RED rather than
dropped. `scripts/preflight.py` prints the gate's verdicts and words, exit 2: run it again.

The recorded four carry the `starved-child` signature, so the table answers them with its UNJUDGED (host) row; the
replay (`scripts/testdata/gate/000002-20261213T180817Z/`, cut from the recorded trx and log) ends `NOT RUN
[host-exhausted]`, and the same texts at 58 % busy show the UNOBSERVED row. On the code at 520392e883 every new gate case
fails (case_11 raises, having no judgement to call; case_12 fails 2 of 3 expectations, case_13 5 of 5, case_14 4 of 4)
and `preflight.py`'s new case fails 3 of 3; the train lane needed no change (it reads any NOT RUN as no verdict and gates
the same worktree again), which its new case confirms.
