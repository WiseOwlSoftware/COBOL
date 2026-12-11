## Entry 4651 — 2026-12-10 21:27 PST — Finish the 1985 suite residue: the ordering lint (PB6853), four portable witnesses (PB6842/PB6843), PB6594 discharged, PB6964 diagnosed

**PB6853.** The portability lint missed three reads of the native collating order. `cobol_source.ordering_issues` (wired in
`generate.py`) now refuses a nonnumeric ordering relation, a SORT/MERGE key with no fixed COLLATING SEQUENCE, a SEARCH ALL ordered
key and an alphanumeric THRU range, unless the program fixes the alphabet to STANDARD-1/2 (§1985:VI.4.4.4 GR6-GR8). `fixed_characters`
was split so `collating_alphabet` is shared. FILE STATUS / RELATIVE KEY items are no longer treated as constants (R4-1); START ... KEY
relations are skipped. Sweep: 143 tests refused; 116 now declare `ALPHABET ISO-SEQ IS STANDARD-1` as their program collating
sequence (WiseOwl 155 of 155 PASS; GnuCOBOL 3.2 verdicts unchanged); 27 alphabet/PCS/COPY/multi-unit tests went back to
`portable: unverified` with their 29 baseline entries removed (suite 85 rows 776 to 794 owed after the four witnesses below).
Status-reads and coverage re-recorded. Not done: R4-2, PB6904's three gaps, START on an indexed key (PB6853 addendum).

**PB6842/PB6843.** Four rows lacked any cleared witness: default operational sign (`pb6842_default_operational_sign_value_85`), Report
Writer sign (`pb6842_report_default_operational_sign_85`; GnuCOBOL prints a corrupt sum counter, recorded
`gnucobol-nonconformance` §1985:XIII.4.4.4 GR1), linkage description governs (`pb6842_linkage_description_governs_reference_85`) and
SYNCHRONIZED (`pb6842_synchronized_items_keep_their_values_85`). The 58 tests themselves are not rewritten; the notes stay `half`
with the next step.

**PB6594.** Discharged: all seven tests are PASS in the baseline since commit 69678c570e.

**PB6964.** No block reproduces (24 parallel 4000-record writers, 12 s, all exit 0). The cost is the per-record two-rename parking in
`LockFileHolder.Rename`; removing it is a protocol change, so the note stays `open` with the exact next step (addendum).

