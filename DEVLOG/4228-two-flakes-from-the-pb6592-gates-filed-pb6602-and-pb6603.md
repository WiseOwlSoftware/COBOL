## Entry 4228 — 2026-12-01 04:15 PST — Two flakes from the PB6592 gates filed: PB6602 and PB6603

Gate run 000007-20261201T113543Z of `pb6592-drift-one-leg`, on a host 100 % busy, reported `filter_population.py --self-test` RED with a false cause: an empty discovery of the Unit assembly read as "every class also exists in Conformance" (PB6602). PB6592's implementer saw `test_orchestrate_lane.ps1` count a backoff of 9 against 8 once under load and pass alone (PB6603). Both are filed open; neither is fixed here.

