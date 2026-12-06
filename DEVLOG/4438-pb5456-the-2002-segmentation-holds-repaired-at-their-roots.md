## Entry 4438 — 2026-12-05 19:37 PST — PB5456: the 2002 segmentation holds repaired at their roots, every edition's block key, one block-disposition writer

**What.** The PB5456 campaign read all forty 2002 slices (1771 units). It held about a dozen groups of units because
the segmentation had misread what the printed page shows:
- tables printed across pages;
- a header's second row;
- a figure's caption;
- annex captions (`Table A.1`);
- `<pre>` blocks of case-mapping data;
- a paragraph cut by a page break;
- three places where the transcription itself was wrong.

Each group was read on the rendered page and fixed at its root, through one mechanism with a self-test. The block key
and the block writer the mint needs are built here too. The campaign's records are not imported; the mint imports them.

**The segmenter (`scripts/spec/text_units.py`).**
- One table-number grammar, `citation.TABLE_NUMBER`. It is read by the caption, a row's table reference, the unit
  ordinal, and cite.py's `Table <t>` designator, so `§2002:A.1.2.4 Table A.1` resolves.
- `figure_caption`, moved here from catalog_prose_holes: a caption is no paragraph.
- `second_header`: a header's second row is part of the header.
- `note_row`: a NOTE row is no row. A legend or footnote row still is; §2002:15.5 Table 22's normative footnote showed
  that the wider test was wrong.
- `data_display`: values with no word in them are text of the unit they are printed in. `display_mask` shares the
  reading, so the prose-holes measure agrees with it.
- The ISO reader now passes each line's page. With it, the segmenter reads:
  - an uncaptioned table on the next page, under the same header or an empty one, as the earlier table's part
    (`_continues`);
  - the row the page cut, joined cell by cell (`_carry_on`);
  - a paragraph that ends no sentence, leads no list and is no list item, across the break, as one paragraph
    (`cut_paragraph`). The first version took a paragraph ending in a dash list as cut (§2002:7.1, its p2 and p3); the
    list-item test fixed that.

**The transcription (`specs/ISO_COBOL_2002.md`).** Five repairs, each checked on its rendered page:
- §2002:8.2's LC_ALL cell (p. 86), joined into its row;
- §2002:9.2.7's colour table (p. 182): the page prints no header, so `black | 0` is a body row;
- §2002:A's "Table 13, ..." list item (p. 676), indented to its list;
- two siblings of the promoted-header class: §2002:5.4's NOTES table (p. 42) and Table E.1's UNLOCK row (p. 736).

The E.1 repair moved two text-layer rows. They are recorded as READ-EXPLAINED residual verdicts, so
`text_layer_diff.py --edition 2002 --check --require-zero` still leaves 0 for a reader.

**The block key and the writer.**
- Each ISO clause the content-keyed scan measures now carries `digest`, the same block key 1985's scan keeps.
  `manifest_units` returns it for every edition. 02u-10's computed digest for §2002:8.5.1.2.1 equals it.
- The ISO block audit and the prose-holes walk both passed `§2002:` labels where the manifest and its records name the
  bare clause number. Both now take the bare key.
- `import_dispositions.dispose_blocks` replaces `refute_blocks`. It is one pure writer for every edition:
  - a slice's `<slice>-blocks.json` reader records, with their refuter records in the slice's refuter file;
  - `rules` with a kind the extraction can type, `not-rules` only on an UPHELD record, or `units`;
  - every decided block takes the key and `refuted`.
- Its proof runs on two real 2002 records copied unchanged into a fixture.

**Numbers.**
- 2002 units: 1772 → 1762. 2023 units: 2316 → 2319. 1985: unchanged.
- 2002 prose holes: 2091 → 2240, of which 152 lines are §2002:D.2.1's pairs, now unit text. Covered by row: 5075 →
  5074; the one lost line is Table A.3's caption, now a caption.
- 187 units changed label or digest. The relabel report is in the coordination scratch directory for the re-read.

**Deferred.** The 1985 reader still passes no page. Giving it one merged §1985:IV.8's two decided tables, so the change
waits on a 1985 hold that needs it. The kb/Work PB5456 addendum records the choice.

