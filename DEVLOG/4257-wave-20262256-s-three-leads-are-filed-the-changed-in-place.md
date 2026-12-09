## Entry 4257 — 2026-12-01 18:24 PST — Wave 20262256's three leads are filed: the changed-in-place read, the READY audit gap, and a repository flake

Wave 20262256 returned three leads that belonged in the register and in no note yet. PB6620 gets an addendum: a stored 1985
read whose member was rewritten in place is never listed as owed, which `code_reads.py plan --edition 1985` on main confirmed
(it prints no row for `FileControlKeyRules.cs`, while PB6502's branch is refused on 11 of them). PB6651 files that
`gate.py --audits-only` lacks `EveryCodeLocation_ResolvesInTheTree`, the sibling of PB6401, behind two red trains of PB6385.
PB6652 files a one-off failure of `RepositoryRelocateTests` and names the suspect: the locator's process-wide cache keyed by file
length and last-write time, which two writes inside one timestamp tick can leave unchanged. Notes only; no code changed.

