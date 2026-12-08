## The external data item identity carries no occurrence (PB6860)

PB6860 filed two harms for `RELATIVE KEY IS T(2)` at `--std 2002`. The re-probe showed the first is no defect: §2002:5.1.3 a) reads
a data-name-n operand as "User-defined word, including qualification and subscription if needed" and §2002:12.3.4.13.2 SR1 only adds that it may be
qualified, so the subscript is legal at 2002 (PB5602's decision, its golden still passes); the note was DISCHARGED on that half. The second half
was real: `ExternalDataItemIdentity` held an `Occurrence` string beside the `Offset` that already places the occurrence, so a subscripted key in one
program and a plain name at the same characters in another were two items and drew COBOL1575. `Occurrence` is deleted from the value, its `Key`
encoding (`<len>:<record>|<offset>|<width>`) and `DataItem.ExternalItemIdentity(occurrence)`, which still takes the subscripts to compute the offset.
Goldens (`12.3.4.13@2002-RELATIVE-KEY-CLAUSE`): `pb6860-external-relative-key-occurrence-same-item-2002` (accepted, prints `B[THIRD-REC ] KEY[   3]`) and
`pb6860-external-relative-key-occurrence-other-item-2002` (COBOL1575, a different offset). Targeted run: 31 conformance tests (pb6860, pb6771, pb5602) passed.
