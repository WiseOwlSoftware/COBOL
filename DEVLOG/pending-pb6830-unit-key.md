## PB6830: a unit of symbols is keyed on its exact text

`text_units.digest` keyed a unit on `cite.norm`, which keeps words only. §2002:13.16.38.5 Table 12 row 4 (`+ | | | | |`)
took the digest of the empty string (da39a3ee5e6b), so no disposition could name it and `cite.py` refused every quotation of
it. Measured in every edition: 2 units of no word (2002 T12.4, 2023 T11.4: the same row) and 4 clause pairs of equal key
and different text (a `+` row and a `-` row in §8.7.1 of 2002 and 2023 and §VI.6.2.2 of 1985; 2002 §6.1.1's `D` and `d`).

Fix: a unit with no word, or flagged by `mark_exact` (another unit of its clause shares its norm key with different text),
is keyed on `exact_form` (symbols and case kept, typography gone); every other unit keeps its key. T12.4 is now
f76b857c6c69. `cite.py --check` passes a quotation of symbols alone as the whole text of one symbol-only unit
(`symbol_form`). `rekey_unit_digests.py` re-keyed 10 manifest entries and 3 refuter files; the held catalogs check GREEN
and no catalog or view changed. Self-tests: text_units case 21 and rekey_unit_digests, shown RED on the old code, and
`cite.py --self-test`. Two findings are not the key: §2002:9.2.3 p3 is carved from `2002-GR-9.2.3-4` once decided (design
point 4), and the §2002:9.2.7 NOTE after a table (a segmentation question, noted in kb/Work/PB6830/).
