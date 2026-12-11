# PB6488: the edition citation net is its last slice (2026-12-10, account 1)

PB5922's examination (`kb/Work/PB5922/2026-12-10-examined.md`) moves the `EditionCitationNet` extension here. When S1-S7 bring the two-arm
ratchet's baseline to 0, extend `tests/WiseOwl.Cobol.Tests.Conformance/EditionCitationNet.cs` to ask `--std 2002` (a `§2014:` or
`§2023:` citation with no `§2002:` one is refused) and `--std 2014` (a `§2023:` citation with no `§2014:` one is refused), and delete
the ratchet: the net is then the plain rule at every edition, as it already is at 1985.
