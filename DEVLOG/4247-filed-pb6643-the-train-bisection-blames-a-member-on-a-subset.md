## Entry 4247 — 2026-12-01 13:53 PST — Filed PB6643: the train bisection blames a member on a subset red that is not the train's failure

Train 20261201T194333Z went red on RuntimeAbiPinDriftTests (PB6606 changes the shipped runtime surface). Its subset b1 (PB6475 alone) passed that case and went red only on a harness non-observation, yet the lane named PB6475 the red member and released PB6606 to the next train. kb/Work PB6643 records the defect (a sibling PB6487 did not sweep): a subset counts as red only when it fails the train's failing case, and a non-observation is never a verdict.

