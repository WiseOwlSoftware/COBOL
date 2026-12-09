## Entry 4360 — 2026-12-04 12:52 PST — PB6747: train 20261204T071813Z red again on the same four harness non-observations

Train 20261204T071813Z failed its gate on four HARNESS NON-OBSERVATIONs (ListingCliTests text/html/json and
AnalyzerBuildsOnceDriftTests); none of its three bisection gates reproduced them. The addendum records the run and narrows
the pattern: the same four cases as train 233643Z, with the ListingCli probe at 0.0 s of its own CPU over 120 s, which points
at a wait in the OEM console probe as a cause to rule out before the host.

