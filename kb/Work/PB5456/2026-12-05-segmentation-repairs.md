## 2026-12-05 - the segmentation repairs, the 2002 block key and the block-disposition writer

The campaign's holds (`E:/COBOL-coord/scratch/pb5456/campaign.md`) are repaired at their roots. Each group was read on
the rendered page (`scripts/render-spec-page.py`), and each fix goes through one mechanism with a self-test
(`scripts/selftests/spec/text_units/test_text_units.py` case 20). This note stays open: the held units are read again,
and then the campaign mints in one landing.

**Each hold group and its root fix.** A fix to the segmenter is used where the Markdown is right; the Markdown is
repaired where its transcription is wrong.
- §2002:6.1.1, held T2.1-3: a table printed across a page break, whose uncaptioned part has the same header. Segmenter:
  `text_units._continues`, which applies when the reader passes each line's page (`extract_rule_catalog.iso_units`).
  The rows are now T1.4-6.
- §2002:6.2, held p2: Figure 1's caption. Segmenter: `text_units.figure_caption`, the one figure-caption reading, moved here
  from catalog_prose_holes. p3-p9 are now p2-p8.
- §2002:8.2, held T1.7 and p2 (page 86): the transcription broke the LC_ALL row's last cell into a paragraph. Markdown: the
  cell is joined, so T1.7 holds its whole text and p2 is gone.
- §2002:8.8.4.2.3, held p1/p2 (pp. 157-158): one paragraph cut by a page break. Segmenter: `text_units.cut_paragraph`. It
  joins text that ends no sentence, leads no list and is no list item. p1 is now 4d43dc7660fd.
- §2002:8.8.4.2.3, held T6: a two-row header that was read as a data table. Segmenter: `text_units.second_header`. T6 is now
  the entries T6.1-5.
- §2002:8.9, held T1, T2, T3.x (pp. 160-162): one borderless list. Its later parts sit under an empty header on the next page.
  Segmenter: `_continues`. It is now one data table, T1 (56fc7c250c7b).
- §2002:8.10, held T2.x (p. 164): the table continues under its repeated header. Segmenter: `_continues`. T2.1-26 are now
  T1.33-58.
- §2002:9.2.7, held T1.x (p. 182): the page prints no header, but the transcription promoted `black | 0` to one. Markdown: an
  empty header goes in, and `black | 0` becomes body row T1.1 (T1.1-8).
- §2002:A, held p4/p5 (pp. 676-677): one list split by the "Table 13, ..." item, transcribed at the margin (line 25618).
  Markdown: the item is indented to its list, so p4 holds the list and p5 is gone.
- §2002:A.1.2.4 and §2002:A.1.2.5, each held p2: annex captions (`Table A.1`, `Table A.2`).
  - The one table-number grammar is `citation.TABLE_NUMBER`. It is read by `text_units.CAPTION`, `tables_named`, the
    unit ordinal, and cite.py's `TABLE_DESIGNATOR`, `unit_designator` and `unit_label`. `citation.UNIT_RULE` and `RULE`
    parse `Table A.1` and `Table A.1 row 3`.
  - The units are now TA.1 and TA.2, and the captions are no paragraph.
  - `cite.py --check "§2002:A.1.2.4 Table A.1" "SEND output-cd PURGE ACCEPT MESSAGE COUNT"` gives `OK`.
- §2002:C.2.1, held T1.2, T2, T3.1-3 (pp. 721-722): Table 1 continues on the next page, where the page cut the Greek row.
  Segmenter: `_continues` for the part, and `text_units._carry_on` for the cut row (the tail is joined cell by cell
  and its line is kept). The rows are T1.1-T1.26, and T1.2 is 13e76c179bdd.
- §2002:D.2.1 items 1-4 (pp. 723-726): the case-mapping pairs, printed in `<pre>` blocks. Segmenter:
  `text_units.data_display`: a display of values with no word in it is text of the unit it is printed in, as
  transcribed. Each item now holds its pairs, and D.2.2 has its p1.
- 02u-15's 48 held units are §2002:8.9's 45 and §2002:8.8.4.2.3's 3, all covered above.
- §2002:B.2 items 16, 17, 18 and 33 are releasable: their keys did not change (16 b97f617cf2b3, 17 6d7b9d7b9b67,
  18 86c6eb3f92f5, 33 55db51c93d28). The mint takes their records as read.

**Siblings found by the same sweeps.**
- Markdown: the §2002:5.4 NOTES table (p. 42) gets an empty header; Table E.1's UNLOCK row (p. 736) is a body row under
  an empty header.
- Segmenter, two-row-header matrices: §2002:8.8.1.1 T4.1-6, 8.8.2 T5.1-6 and 13.16.38.5 T12.1-5.
- `text_units.note_row`: a NOTE row of a table is no row. Legend and footnote rows stay rows; §2002:15.5 Table 22's
  normative footnote row is still T22.77.
- 2023 (every unit pending):
  - the 2023 clause 6.3.1's figure caption is gone, so p3-p10 become p2-p9.
  - the 2023 clause 13.18.40.6 T11 becomes the matrix rows T11.1-5.
  - the 2023 clause C.2 p1 now holds its data fence.
- The margin-line sweep found only line 25618, and the cut-cell sweep found only §2002:8.2.

**THE BLOCK KEY, every edition's (part b).**
- `extract_rule_catalog.unharvested_rule_blocks` now gives each clause it measures `digest`, the `text_units.digest`
  of the whole body. Page furniture is removed (`furniture`) as 1985's scan removes it.
- `IsoCatalog.measured` carries the key, and `manifest_units` returns it for every edition.
- `text_units.block_refusals` takes the manifest's bare clause keys (the keys its records name) and prints
  `label(clause)`. Before this change, the ISO audit passed `§2002:` labels, which no record names.
- The prose-holes ISO walk had the same defect, and it is fixed the same way: `catalog_prose_holes.walk_iso` reads
  `manifest_units` and holds a block to its key.
- 02u-10's not-rules record for §2002:8.5.1.2.1 carries digest 21e7630af32c, the same digest the new key measures.

**THE BLOCK-DISPOSITION WRITER (part b).**
- `import_dispositions.dispose_blocks` is one pure function for every edition, and it replaces `refute_blocks`.
- Its input:
  - a slice's block reader records (`<slice>-blocks.json`);
  - the slice's refuter records (`unit` = the clause; a unit's record is passed over);
  - `--blocks <slice>`, which holds refuter records alone (1985's 85b-01).
- The latest reader record wins, and its own slice's refuter corrects it (`corrected_block`).
- A `not-rules` disposition stands only on an UPHELD record. A `rules` disposition needs a kind the extraction types its
  rows by (`block_kind_refusal`: SR/GR/AR/RV, or an `items` map naming every item, or `sublists`).
- Every block a record decides takes the block key and `refuted`.
- Refused:
  - a record of no block;
  - a block the scan does not measure;
  - a pending block no record decides.
- A run that decides blocks sets `not-rules-refuted`.
- The proof is `test_import_dispositions.case_09`, run over two real records copied unchanged into
  `scripts/selftests/spec/import_dispositions/fixtures.py` (`BLOCKS_2002`):
  - 02u-10's not-rules record for §2002:8.5.1.2.1, with its UPHELD refuter record;
  - 02u-01's rules record for §2002:6, with its items map.
- The campaign's records are NOT imported here.

**Measured on this tree.**
- `text_layer_diff.py --edition 2002 --check --require-zero` gives `0 likely error(s) · 0 unexplained · ... left for a
  reader: 0`.
  - The p. 736 Table E.1 repair moved two rows. Both are recorded as READ-EXPLAINED residual verdicts (TABLE/FIGURE,
    read on the rendered page).
  - TABLE-HEADER went from 10 to 9.
- 2002 units: 1772 before, 1762 after (1761 pending, 1 rows). 2023 units: 2316 before, 2319 after. 1985 is unchanged
  (1520).
- `catalog_prose_holes --edition 2002`, before and after:
  - printed paragraphs: 7166 → 7314;
  - nothing covers: 2091 → 2240;
  - covered by row: 5075 → 5074;
  - section D: 9 → 161.
- The rise in printed paragraphs comes from 152 lines of §2002:D.2.1's case-mapping pairs. They are now text of the
  pending items, so they count until those items are disposed.
- Four lines left the count: the 8.2 cell, now in its row, and the captions of Tables A.1, A.2 and A.3, now read as
  captions and not as prose. The caption of Table A.3 was the one covered line, so covered by row fell by one.
- `extract_rule_catalog.py --held --check` gives `=== RULE CATALOGS: GREEN — 1985 ok · 2002 ok · 2023 ok ===`.
  `--edition 2002 --unit-candidates`: 1762 units, 1049 paired.
- `scripts/spec/data/margin-levels-2002.json` was re-measured. Its record of §2002:A.2.6.3's "Table A.3" caption is
  gone, because a caption is no paragraph.
- The relabel report is `E:/COBOL-coord/scratch/pb5456/relabel-worktree-agent-afc624fe1233e0826.json`, with 187
  changed units. 2002: 62 moved, 12 rewritten, 52 retired, 45 new. 2023: 8 moved, 2 rewritten, 1 retired, 5 new.
  A record of a moved unit is re-keyed. A record of a rewritten, retired or new unit is read again.

**Deferred, by decision.**
- THE 1985 READER PASSES NO PAGE.
  - What happened: giving `rule_catalog_1985`'s segmentation the page pass merged the 1985 clause IV.8's two minted tables. T1
    and T2 are both decided SR, with inventory and lineage records.
  - The 1985 page breaks there still need their own reading.
  - The choice: 1985 keeps its segmentation unchanged until a 1985 hold asks for the page pass. That case is account
    2's 1985 work. Taking the page pass now would orphan decided rows to repair no hold.
- cite.py and the units read the transcription's characters, character references included. 2002 holds 408 lines with
  `&lt;`, `&gt;` or `&amp;`. A quotation of §2002:D.2.1's pairs must therefore be written as transcribed
  (`&lt;U0041&gt;`). Decoding them is an edition-wide change of `cite.norm` that moves every digest. It is a lead for
  the mint's reader brief, not a change made here.
