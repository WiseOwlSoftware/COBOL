# PB7077 — not started in wave 20262477 group A: what it starts from

Wave 20262477 group A built PB7066 and PB7082 and stopped at its turn budget before this note. It starts from the
journal built there: the bisection is `train_lane.locate` and `next_subset` over the `bisect` and `located` events, and
`train.bisect_next` is the search they call. `locate` replaces that search with section 4's probes; `probe`, `flake`
and `main-red` are new journal events (train_state.EVENTS and fold), and a MAIN RED record makes `plan` build nothing
(beside `held`). The replay harness (`lane_replay.py`) takes the probe answers as a planted effect beside `outcome`,
and its sweep then covers the new phases with no new code. `lane_measure.py` counts whole-population gates spent on
attribution as the `gate-read` events of `-b<k>` subjects: the acceptance figure reads 65 subset gates before.
