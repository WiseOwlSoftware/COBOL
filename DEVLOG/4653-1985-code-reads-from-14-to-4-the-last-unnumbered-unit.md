## Entry 4653 — 2026-12-10 22:10 PST — 1985 code reads from 14 to 4, the last unnumbered unit numbered, PB6213 PB6745 PB6784 closed

`python scripts/spec/edition_status.py --edition 1985` before: inventory GAP 1 (0 rows + 1 unit of unnumbered text pending), code reads 14
(6 owed a read, 2 owed a re-read, 6 undecided; 9 stale). After: inventory GAP 0 of 3110 rows, code reads 4
(2 owed a read, 0 owed a re-read, 2 undecided: the two undecided records of 1985-GR-VII.1.3.5-3 and 1985-GR-VII.4.7.4-9, each counted
once owed and once undecided, are left to the PB6967/PB6968 branch); the verdict line reads `EDITION 1985: NOT COMPLETE — 4 code reads`.

**The unnumbered unit (§1985:III.2 p331).** The two NOTEs printed after the COBOL character set table (page III-4) were the one unit of the
1985 text with no disposition. Reader record: `restates` three rows. Its independent refuter OVERTURNED it: NOTE 2 is a live definition
(lowercase letters are equivalent to uppercase in every character-string and text word except in nonnumeric literals and some PICTURE symbols),
which COPY GR5b and REPLACE GR6b point back to, and no named row states it (SR-IV.4.2.2.1-p1 covers COBOL words only, SR-VI.5.9.3-3 PICTURE
strings only). Disposed GR through `import_dispositions.py --edition 1985 --slices 85z-01` (refuter record
`docs/rearchitecture/spec-dispositions-1985/85z-01-refute.jsonl`), the catalog regenerated (row `1985-GR-III.2-p331`, 3109 to 3110), own
witness `conformance-suite/cases/III@1985-section-preamble/1985-GR-III_2-p331` (lowercase words and data-names equal their uppercase,
nonnumeric literals "abc" and "ABC" distinct; run at --std 85: EXPECT MATCH), recorded CONFORMS through `record_verdicts.py --edition 1985`.

**Four of the six undecided reads** (1985-GR-VII.1.3.5-3 and 1985-GR-VII.4.7.4-9 went to another branch, PB6967 and PB6968) were decided from the 1985 text by independent adjudicators, probes re-run at --std 85 on this tree; the ruling is
`kb/Work/PB6745/2026-12-10-code-read-adjudications.md`. Two refuter findings (VII.2.8.4-3, VII.3.8.4-3) were defects already fixed by landed
notes (PB6965 REVERSED on a line-delimited file, PB6966 REWRITE length on a fixed file). XII.2.3-9 and XII.3.3-7 rest on determination D-TW1; one adjudicator read
IV.4.2.1 SR1/SR2 the other way for `==,==`, recorded as a lead in the ruling.

**The two reads owed a re-read** (IX.2.5.4-4, IX.2.7.4-3: `RecordLayout.KeyWindowOf` is now `FileKeyMatching.KeyWindowOf`, not a pure move)
were re-read fresh and refuted (both UPHELD) and imported with `code_reads.py import --replace`.

**Notes closed.** PB6784: `1985-GR-XIII.3.10.10-3` re-decided CHANGED (its NEXT PAGE arm differs from §2023:13.18.35.4 GR5a, PB6778's ruling)
through `record_verdicts.py`. PB6213: the edition-consulted entry of `1985-SR-VI.6.17.3-2` states GateSr5's three rows again (re-read,
refuted, replaced). PB6745: the PB6672 half was imported earlier; the PB6523 half is owed only if that branch deletes the members, which are
still on main.

The nine stale records belong to rows that are no longer KEPT (their rows carry their own verdicts), so no read is owed for them and the
importer refuses a read of such a row; they stay as stored.

