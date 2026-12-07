## Entry 4491 — 2026-12-07 13:29 PST — The merge group's shard weights are regenerated: 38 new test classes were dealt as weightless

The nightly of 2026-12-06 (run 47681590481) was red on three jobs. Two had already cleared on main 70b5f0184e: the
toolchain pins are at the publishers' newest releases (gh 2.106.1, uv 0.13.13, semgrep 1.188.0), and
`ci_bounds.py --durations` reads GREEN because its 20-run window no longer holds the 25-minute Windows runner-drift run.
The third, the shard spread, still read `1.59x OVER (> 1.50x)`: 38 test classes added since the weights of PB6837 were
absent from `tests/_shared/test-weights.json`, so they were dealt as weightless (0.26 of a mean shard, the heaviest
`UnconvertedCSharpRatchetDriftTests` at 41 s). `python scripts/shard_weights.py generate` rewrote the file from the newest
successful merge-group runs: 1,503 classes from 4 observations. A weight moves balance, never a case; the next nightly's
`Shard spread` job is the measure (kb/Work PB6891).

