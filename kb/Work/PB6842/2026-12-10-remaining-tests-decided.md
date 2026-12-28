**2026-12-10 (second pass): the 58 tests of PB6842 and PB6843 are decided: 39 cleared, 19 stay out each with its reason in its header.**
Measured at this head with `grep -l "portable: unverified"` over the 58 paths of the two notes: 19 carry the mark. The rewrite
reach the first pass left (shape (a), adjacent operands with no separator) was done by hand then (`pb1279`,
`1985-GR-VI_1_2-p2` and the rest are cleared); `rewrite.py` was run again over the 21 that then stayed
(`E:/COBOL-coord/scratch/finish-1985-suite2/rw1.log`): DIFF 6, SKIP 14, OK 1. All six DIFF are tests whose point is the item's own
form (negative zero, the characters a character channel stored, a signed picture under BLANK WHEN ZERO, a debugging line), the
SKIPs have no numeric DISPLAY the rewriter reads, and the one OK (`pb873`) is refused by the storage lint (its item is written
through a REDEFINES). So no `rewrite.py` arm is added: a field-by-field compare would prove only the tests that are already
cleared, and a separator insertion cannot make a representation test portable (the edited view removes what it observes).

**Cleared in this pass (2), by hand, each run on Wise Owl and on GnuCOBOL 3.2 under WSL:**
- `pb5793_list_separator_where_space`: each DISPLAY of a numeric item goes through `MOVE R TO R-A` (PIC XX) and `MOVE E OF, G (J) TO
  E-A` (PIC X), which keeps the comma-separator references the test pins. Wise Owl PASS, output equal to the old `.out`. GnuCOBOL FAIL
  (its parser refuses a separator comma in a subscript list), recorded `gnucobol-nonconformance`, §1985:IV.4.2.1 SR2.
- `pb5787-linage-counter-nearest-container-1985`: the contained program gets a WORKING-STORAGE SECTION and displays the counter
  through `PIC Z9`. Its `.out` line 2 read `D UNQ=04`, against the header's own derivation (both lines show ` 4`); it now reads
  `D UNQ= 4`. Wise Owl PASS. GnuCOBOL FAIL (`invalid LINAGE-COUNTER usage` for the unqualified reference), the recorded cause stands
  (§1985:IV.4.3.8.1 SR1).

**Stay out, 19, each now with a `kb/Work PB6842: NOT PORTABLE.` paragraph in its header** (the six that already had a
PB6904 reason are unchanged; `g85_pb5856` got one, written here):

| kind | tests | the reason |
|---|---|---|
| representation of a signed or computational item | pb803, pb873, pb535, pb1054, g85_f09_02 | the operational sign and a computational item's bytes are the implementor's (§1985:VI.5.12.4 GR4, §1985:VI.5.14.4 GR4) |
| negative zero | pb1128, pb5852 | an edited view of zero shows the value, not the retained sign |
| characters a channel stored / a picture reading | pb992, pb5191 | the item's own printed form is the point (§2023:14.9.11.4 GR1) |
| debugging | 1985-GR-XV_1_2-p2, pb5296 | the object time switch is outside the program (§1985:XV.1.3.4) |
| usage not in the 1985 format | pb420, float_intrinsic, pb560, g85_pb5856 | COMP-1/COMP-2/COMP-3 are no 1985 usage (§1985:VI.5.14.2) |
| undefined or implementor-defined result | pb1910 (overlapping MOVE, §2023:14.6.10 GR1), pb5125 (the largest relative key), pb1759 (HIGH-VALUE and the record bytes), pb1153 (the counter registers' image) | |

Counts. PB6842's 28 tests: 20 cleared, 8 stay (pb992, pb1128, pb5125, pb1153, pb5852, g85_pb5856, 1985-GR-XV_1_2-p2, pb5296).
PB6843's 30 tests: 19 cleared, 11 stay (pb535, pb1054, pb803, pb560, pb873, pb1910, pb420, float_intrinsic, pb1759, g85_f09_02,
pb5191). The kinds PB6843 asked to count: value-observing and routed or cleared 19; representation or usage-format, staying 11.

**Rows `1985-GR-XV.1.2-p2` and `1985-GR-XV.1.3.4-p1`: the decision.** §1985:XV.1.3.4 p1: "This switch cannot be addressed in the
program; it is controlled outside the COBOL environment." (checked: `cite.py --check "§1985:XV.1.3.4"`). Whether the debugging
code runs is therefore set by the implementor's environment, so no program text makes a second compiler show the effect the rows
state ("Debug level 2 provides the full COBOL debugging facility", `1985-GR-XV.1.2-p2`; "If the switch is on, all the effects of
the debugging language written in the source program are permitted", `1985-GR-XV.1.3.4-p1`): the rows have no portable witness
and need none to be owed one. Their witnesses are `1985-GR-XV_1_2-p2` and `pb5296-...`, Wise Owl-tree tests that run with the switch
on and stay `portable: unverified`. The register's own form for this is a derivation row in docs/CONFORMANCE.md section 8
(`DESIGN-spec-conformance-review.md` section 1.1), which needs a signature (the owner's, or a deciding session beside an UPHELD
`cobol-refuter` record); this lane has neither, so the row is not written here.

**Remainder, exact:** write `DRV-1985-GR-XV.1.2-p2` and `DRV-1985-GR-XV.1.3.4-p1` in docs/CONFORMANCE.md section 8 with the
argument above under the arm the signer picks, run `python scripts/spec/audit_derivations.py --check`, and the two rows leave
`accepted-uncleared`. Everything else of this note is finished; status `landed`.
