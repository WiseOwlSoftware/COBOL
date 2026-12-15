## 1985 suite: the last observable row closes on a derivation and the last three NIST units take their rows

After the crosswalk stack, `suite_status.py --edition 85` read rows 1 and NIST 19 (the spec for this work expected 3 and 35; the
two rows `1985-GR-VI.4.4.4-7` and `-8` were already witnessed by `w85_pb7024_collating_relations_sort`, a cleared test).

**The row.** `1985-GR-XIV.2.2.4-18` (§1985:XIV.2.2.4 GR18) states only that the user must keep the destination count valid; its
one test is not portable. An independent refuter ruled it a derivation: the consequence of a violation is GR17's error, witnessed
under `1985-GR-XIV.2.2.4-17`. It closes on the `indistinguishable-consequent` arm: the register row, the UPHELD record, the
signature `claude: 2026-12-14` (decision note PB7188), and a store record that retires the non-portable test-ref and restates the
notes. Sixteen CM102M and CM202M units that owed it are met.

**The units.** DB105A's two table-driven name-lister moves take the rows every other unit of the program carries; OBIC3A's one print
move takes the rows of the two tests its callers report (CALL, STOP RUN, SORT and its segmentation rule), since the PAR-NAME
enumeration reads neither caller's PARAGRAPH-NAME. Every row was already witnessed.

Suite status: rows 1 to 0, NIST 19 to 0. Points 326 and awaiting 1 are other work.
