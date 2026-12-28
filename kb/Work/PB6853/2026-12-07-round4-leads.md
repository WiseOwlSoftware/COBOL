## 2026-12-07 - three leads from the round-4 review of PB6843's branch (merge 9367e098d5)

The round-4 review of `worktree-wf_730b9d1b-fff-1` (head 40e3b99a48, verdict CLEAN, findings file
`E:\COBOL-coord\scratch\review-wf_730b9d1b-fff-1.jsonl`, probes in `...\review-wf_730b9d1b-fff-1\r4\`) left three low
leads on the collating lint this note owns. No test in any suite is affected today; each is a hole the lint should close
when this note is worked.

- **R4-1** `conformance-suite/harness/cobol_source.py` `_constant_values` (about line 2088): an item counts as constant
  when no procedure statement names it as a receiver. A FILE STATUS IS or RELATIVE KEY IS item is written by I/O
  statements that never name it. Probe: `FS PIC XX VALUE '00'` with `FILE STATUS IS FS`, then `OPEN`, then
  `ORD-MAX (FS '00')`: the lint admits it as a tie, but at run time FS can hold '35' and the result reads the native
  sequence. Fix: the items a file's clauses name (FILE STATUS, RELATIVE KEY, RECORD KEY, LINAGE-COUNTER) are written.
- **R4-2** `cobol_source.py` `_INVERSE` comment (about line 1984): it says ORD and CHAR are inverses "in any collating
  sequence". ORD (CHAR (n)) is n only for an integer n from 1 to the number of character positions
  (§1989:A.2.9.3 AR2), so `ORD (CHAR (257))` and `ORD (CHAR (N))` of an item are admitted today; CHAR (ORD (c)) is not c
  under an ALSO phrase (§1989:A.2.9.4 RV1). Fix: admit the round trip only for a literal n in range, and only with no
  ALSO in the program's alphabet; correct the comment.
- **R4-3** this note's scan ("157 of 2261, an upper bound") omits SEARCH ALL on a nonnumeric key, whose result depends
  on the table being ordered in the program collating sequence (§1985:VI.6.22.4 GR3a; 77 files under `cases/` hold
  SEARCH ALL), and relation conditions with a function-result operand. The scan's command was not recorded, so the
  figure cannot be reproduced. Treat 157 as a partial count until the scan is re-run with those shapes and its command
  is recorded here.
