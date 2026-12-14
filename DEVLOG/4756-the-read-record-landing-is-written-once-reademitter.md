## Entry 4756 — 2026-12-13 17:54 PST — The READ record landing is written once (ReadEmitter.EmitRecordLanding)

This is a behavior-neutral restructure of the lowering (wave 20262476, group E, kb/Work PB6323). The architecture oracle
proves it: `=== ARCH-ORACLE: IDENTICAL — 24756 cases (baseline 46a3187cbb6b, new 46a3187cbb6b-dirty) ===`, and again
`IDENTICAL` after the closed-record fix below.

Three sites wrote the same landing protocol: the sequential READ, the keyed READ, and the as-if READ of a SORT/MERGE USING
file. Each stored the record area, judged an ODO record past its maximum (§2023:9.1.13.6 GR4b), and stored the read
length and the relative key. The re-probe found all three copies still in the tree.

`ReadEmitter.EmitRecordLanding` now holds the protocol once. Its `ReadVerdict` says how each caller learns that the READ
was unsuccessful: a status local, a success flag, or the end of the transfer. `ReadVerdict` is a closed record, and the
unsuccessful lines come from a switch expression over it, so a new verdict is CS8509. Each verdict keeps its original
emitted text except the citation, now canonical (`§2023:9.1.13.6 GR4b`, cite.py: `the text is in GR4b`). `EmitSuccessfulLanding` and `EmitRelativeKeyStore` (moved from `SortEmitter`) store the length and the key
for a successful READ, and the keyed WRITE's relative-key store calls the same member. `KeyedIoEmitter` lost the
`ArithmeticEmitter` parameter it no longer reads.

Pins:
- `ExtractBoundaryDriftTests.TheReadRecordLanding_IsWrittenOnlyByTheReadEmitter` pins that only the READ emitter spells
  the landing's runtime calls.
- The unconverted-sites list names `ReadEmitter.EmitRecordLanding` in place of the deleted `EmitImplicitReadLanding`.
- DESIGN-architecture-review §8.3's SequentialIoEmitter row names the one protocol.
- Four inventory rows that cited `SortEmitter.cs#EmitRelativeKeyStore` were re-sited through record_verdicts batches.
  GAP is unchanged in every edition: 2023 0→0, 2002 2548→2548, 1985 0→0.

The preflight's ThrowArmRatchet found a `default: throw` arm on the first cut. Making the record closed removed it.

The group's second note, PB6372 (the ArithmeticEmitter extract), is on its own branch. That branch's moves owe 21 1985
code reads a re-read before it can land.

The gate's CITATIONS audit refused the moved `§2023:9.1.13.6 item 4 b)` spelling, so every line this change adds now cites
`§2023:9.1.13.6 GR4b`, and the resolve baseline lost its 14 entries for the old sites (1705 to 1691). This one change is
intended in the emitted C#: the oracle then reported `DIFFERENT — 10 of 24756 cases`, and a sweep of all ten captures
(CSHARP and TREE) found no difference except that comment.

