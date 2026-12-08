## Entry 4536 — 2026-12-08 13:33 PST — PB6932: Run summaries back on Run in four description-completion passes

PB6447 put Stage and CompleteAhead between the Run summary and Run in SynthesizeImpliedPicturesPass, ExpandTypesPass, UsageInheritancePass and InheritSignClausesPass, so each summary documented Stage. Re-probe: the four files showed the misplacement on this tree. Each summary now sits on Run (the cref targets resolve to documented members); Stage gets a one-line summary. Comment-only; debug build 0 warnings, 0 errors. No goldens (no behaviour change); closes_rows empty with a reason.

