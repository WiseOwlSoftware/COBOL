## Entry 4111 — 2026-11-28 15:08 PST — COBOL 2014 judges a user-defined word by its own Annex B (PB6221)

`Edition2014` in `CobolCharacterRepertoire` was 2023's Annex B.3 with Annex E reversed. The reversal kept U+00B5 and the
other special characters of 2014's Annex B in the `NotFirst` class, so a word ending in one (`01 Xµ`) compiled at
`--std 2014` although §2014:8.1.2.1 GR4b bars special and combining characters from the first and the last place.
Re-probe on this build before the fix: `Xµ` accepted at 2014 (the note's repro); `µX` was already refused (first place).

Fix: the generator (`scripts/spec/gen_annex_bc.py`) now transcribes `B2014Letters`, `B2014Special` and `B2014Additional`
(B.3.1 by row label, B.3.2's MIDDLE DOT) beside `B2014Combining`; `Edition2014` makes the special and combining
characters `Medial` and the rest `Anywhere`, as `Edition2002` does (PB5702). The `NotFirst` arm of `Violation` is now
2023's alone. `AnnexBCDriftTests.Edition2014Repertoire_IsAnnexB_WithSpecialAndCombiningMedial` pins the lists to the
spec text, every position to GR4b, and the 2014 repertoire to 2023's Annex E reversed (an independent derivation).
Goldens: `pb6221-annex-b-special-character-last-in-a-word-2014` and `...-first-in-a-word-2014`, refused at 2014 with
COBOL2773. No inventory row exists for the rule at 2014, so `closes_rows` stays empty.

