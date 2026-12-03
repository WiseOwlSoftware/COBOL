## Entry 4321 — 2026-12-03 07:25 PST — Four 1985 diagnostic defects are filed (PB6711 to PB6714)

The 1985 code re-read on `worktree-wf_dd592772-57f-1` (report w20262221a) found four diagnostics that refuse correctly but
explain wrongly at `--std 85`. The operator wrote the notes on 2026-12-02 and exited before committing them; a resume unit
on 2026-12-03 committed them as written. PB6711: a declared switch mnemonic-name in MOVE draws COBOL1639 "not defined".
PB6712: three 85 diagnostics cite 2023 clauses, and `EditionCitationNet` covers only what the 85 goldens trigger. PB6713:
COBOL2729 explains `LINE-COUNTER OF file-name` by GLOBAL scope instead of §1985:XIII.3.5.3 SR3. PB6714: computer-name
diagnostics for LENGTH, RANDOM, SUM, ENTER and a trailing hyphen.

