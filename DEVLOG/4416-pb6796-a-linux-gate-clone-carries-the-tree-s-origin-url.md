## Entry 4416 — 2026-12-05 07:39 PST — PB6796: a Linux gate clone carries the tree's origin URL

`linux-gate.sh` ran every leg in a `--shared` clone whose origin was the source's path, so the guard hook judged a push to
the GitHub URL a push elsewhere there: 6 of its self-test's cases red on Linux only. `pin_origin` now gives the clone the
tree's origin URL, and a push URL no push reaches, so a gate clone publishes nothing anywhere. The same run found the Linux
NIST guard's 85 TERMINATES check over-strict since PB6783, filed beside PB6787.

