## Entry 4165 — 2026-11-29 23:06 PST — kb/Work: file PB6506 from the PB6481 train review lead

The review of train-20261130T061122Z (carrying PB6481) found that steps 9-13 moved members off `SymbolTable` while crefs, comments and design text still name it as their owner. I filed the lead as PB6506 (defect, MINOR, area binding) with the sites as the review gave them and the grep that sweeps the rest. No code changed.

