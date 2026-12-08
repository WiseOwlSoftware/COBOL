## Entry 4522 — 2026-12-08 09:37 PST — The implementer's preflight also runs the drift classes that govern its diff (kb/Work PB6922)

All three PB6912 checkpoints of 2026-12-08 went RED at the gate on drift tests that pin a count across the tree: throw-arm
ratchets, name-comparison classifications, unrooted qualified names and pinned runtime members. Each red was bookkeeping
the change owed, and each cost a whole gate and a fix round. The owner asked why that bookkeeping is not done when the code
is added. The cause was that an implementer runs a test filter it picks by topic, and a census ratchet is not named for the
code it counts. The declared preflight holds only classes under a 16 s budget.

`scripts/preflight.py` now also runs every drift class that governs a file the branch changes against its merge base, read
from the drift-rule index's per-file query. It places each class by the measured weights file and caps it at 100 s, with
one declared exclusion (AnalyzerBuildsOnce, PB6641), and names what it leaves to the gate. On PB6912's step-4a diff that is
200 of 201 governing classes, about 600 s of class time across four parallel hosts. Those 200 include three of
that checkpoint's four reds. The fourth (RuntimeMemberNames) and step 3's EmitTreeShape read built assemblies by reflection,
which the index cannot place yet (PB6923). The
self-test gains two cases, and the design doc, the implementer's rule 8 and the dispatch spec say what the preflight runs.

