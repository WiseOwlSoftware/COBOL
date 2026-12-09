## Entry 4125 — 2026-11-28 21:15 PST — PB5151 discharged: a TYPE copy's COBOL6862 is already reported at the TYPE user

Re-probe on the wave-20262192 build: a GLOBAL `DUP` beside a TYPEDEF holding `DUP`, copied by two items, gives COBOL6862 at each copying entry's line (9 and 10), never at the template member. PB5629 (d7db32e6bb) landed that through `DataItem.ReferenceSite`. One report per copy is correct, since each copy is its own data item of the source element (§2023:13.18.57.4 GR1). Note PB5151 retired with that evidence; no code change.

