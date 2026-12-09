## Entry 4316 — 2026-12-03 05:32 PST — PB6502: FileEntryFormats and FileControlKeyScreen leave FileControlKeyRules.cs

PB6474 split `FileControlKeyRules.cs` but left two jobs in it: the SELECT-entry format table (`EntryClauses`,
`RequiredClauses`, `FileControlFormat1985`, the `...Marker` readers) and the screen driver (`Screen`, `ScreenRole`,
`KindOf`, `HasApplicableRule`, `Roles`). Fifteen stored 1985 code reads named those members, and the landing check refused
the move until they were re-read.

**Mechanism.** Wave 20262256 group C moved both by line range into `FileEntryFormats.cs` and `FileControlKeyScreen.cs`,
token-identical, with `using static` keeping the bare names in `Screen` and the `Rules` rows. The one caller
(`FileControlBinder.ResolveFiles`), every cref and the design docs (FILES_DESIGN, VERSION_CHANGE_REFERENCE, DOC-A.1-71)
follow; no forwarder is left. The oracle printed `=== ARCH-ORACLE: IDENTICAL — 24063 cases ===` at its base. The 1985
re-read lane re-read the 11 reads whose text predated PB6474 (9 confirmed; GR-VIII.2.3.4-5 ruled CONFORMS and
SR-IX.2.7.3-4 PARTIAL, filing PB6682).

**This finish.** The six commits were cherry-picked onto main e25341c8bc without conflict, and the landing check now
prints "no stored code read names code this change moves". record_verdicts batches re-site the 11 inventory rows that
named a moved member, and restate the prose of two more rows; the GAP count is unchanged in all three editions. The
RepoDrift clamp `EveryScreenedRuleInTheInventory_IsARowInTheTable` treats the screen's three types as "here", because
FMT-12.4.5.1 is now credited to `FileEntryFormats` and `FileControlKeyScreen`.

**Self-review.** Architecture: one job per type (rule table, format table, driver), and no alias is left. Duplication: the
format list is written once. Performance: the bodies are unchanged. Tests: Unit FileControlKeyRuleDriftTests and the
RepoDrift clamp pass.

