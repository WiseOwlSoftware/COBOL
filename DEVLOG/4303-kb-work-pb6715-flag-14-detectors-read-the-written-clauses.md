## Entry 4303 — 2026-12-02 23:06 PST — kb/Work PB6715: FLAG-14 detectors read the written clauses, not the TYPE-expanded description

Files the defect that wave 20262274 group c found while doing PB6679: a FLAG-14 data-description detector reads the
entry's written clauses, so an item described by a TYPE clause (§2023:13.18.57.4 GR1) gets a spurious VALUE-FIG-CON-LENGTH
flag and no VALUE-ZERO flag (§2023:7.3.15.4 GR4 k, l). Reproduced at --std 2023 on the 2026-12-02 Debug build. The fix
reads the bound DataItem and lands from the fix lane with goldens.

