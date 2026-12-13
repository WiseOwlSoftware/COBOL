## 2026-12-12 - the "no-reason-recorded" bucket run through the lint (wave 20262481, group A)

Method step 1 run on this tree: `clear.py --report` over the seven folders holding the bucket (`VI.4.4@1985-OBJECT-COMPUTER-PARAGRAPH`,
`XVI.2.2@...`, `IV.4.4@...`, `VI.4.5@...`, `12.3.7-SPECIAL-NAMES`, `XI.4.4@...`, `VII.3.7@...`): 26 candidates, **0 cleared**. The 19 tests
of the bucket that carry no reason in the header split by what the lint (or the status-read record) said:

- 14 are refused for the native collating sequence, the bucket's own cause: an ordering relation, a THRU range of alphanumeric
  literals, a SORT or MERGE on a nonnumeric key, or FUNCTION ORD (`g85_bf07_01`, `g85_bf07_02`, `g85_f06_01`, `g85_f06_03`,
  `1985-FMT-VI_4_4_2`, `1985-FMT-XVI_2_2_2`, `1985-GR-VI_4_5_4-4`, `1985-GR-XVI_2_2_4-2`, `pb5298_collating_then_segment_limit`,
  `pb5298_collating_then_segment_limit_is`, `l1c30_alphabet_count_at_native_bound`, `l1c30_thru_through_equivalent`,
  `pb1557_full_alphabet_ordinals_85`, `pb770_alphabet_repertoire_85`, `pb793_code_name_alphabets_85`).
- `1985-GR-IV_4_4_4-T1_1`, `1985-GR-VI_4_4_4-8` and `pb5628_release_in_called_contained_program_85` pass the lint but the
  status-read record had no reading of them; with the mark stripped by hand and `status_reads.py --edition 85 --record` run, the
  generator then refused `g85_bf07_01`, `g85_bf07_02`, `g85_f06_01` and `pb5628` for the same native-sequence reason (SORT on a nonnumeric key), so
  none clears. The change was reverted.
- `pb7007_linage_violation_then_advancing_page_85` displays the implementor's 9x status (`measurements/gnucobol.json`: cobc spells it 57).

So bucket 1's method clears nothing: all 19 join bucket "native-character-set" (or the status bucket) and need step 2's per-row
ruling (a portable witness for the row, or the new witness kind of a row no portable program observes), which is a design change
(decision note, design sections 4.1, 6.1 and 8, `obligations.py` with its self-test, tooling on its own branch) and is not started.
