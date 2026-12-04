## Entry 4361 — 2026-12-04 12:58 PST — An item described in a REDEFINES of an external record is an external data item (PB6741, PB6742)

**PB6741.** The PB6720 re-read refuter found that `01 EXT-R REDEFINES EXT-K` (EXT-K `IS EXTERNAL`) with `REL-KEY` under it, named as the
RELATIVE KEY of an `FD ... IS EXTERNAL` file, was refused COBOL1624 at every edition, although the runtime shares that storage. Re-probe on
this tree reproduced it (`g8redef-002` shape, --std 85 and 2023). Cause: `DataItem.ExternalItemIdentity` asked only `HasExternalAttribute`
(the root's EXTERNAL clause, type or external FD), and the redefining record has none of them (the EXTERNAL clause may not sit beside
REDEFINES, §2023:13.16.3 SR5). Fix at the one place: `ExternalItemIdentity` now asks a private `ExternalStorageRecord`, the item's own
record when external, else the external record at the end of a written-REDEFINES chain; the identity then carries that record's storage name
and the item's offset in the redefining record (which starts at the target's first character). `HasExternalAttribute` is unchanged, so the
external-record-name rules, ODO and type-expansion readers do not start treating the redefiner as an external record. Sibling sweep: every
reader of `ExternalItemIdentity` (RELATIVE KEY, FILE STATUS, PADDING CHARACTER, LINAGE operands, `FileEntryIdentity`) goes through that
method, so all take the fix. `g8rename-002` (same characters, different names, COBOL1575) stays as PB5857 decided.
Goldens: `pb6741-external-relative-key-under-redefines-85` (runs: `W 00`, `KEY=3`) and the refused
`pb6741-nonexternal-redefines-relative-key-refused` (COBOL1624, every edition); the row `1985-GR-VIII.2.4.4-8` took both as witnesses.

**PB6742.** Adjudicated, no change: §2023:13.18.35.4 GR2 makes a report group that cannot be printed on one page the run-time condition
EC-REPORT-PAGE-LIMIT with undefined results; the 2023 syntax rules (13.18.35.3 SR6) bound only absolute lines, and the probe's report
footing is all relative. The 85 refusal rests on the fixed page-footing LINE-COUNTER 2002+ does not have. With checking on, the probe raises
EC-REPORT-PAGE-LIMIT.

