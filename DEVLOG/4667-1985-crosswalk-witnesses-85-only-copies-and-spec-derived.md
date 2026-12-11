## Entry 4667 — 2026-12-11 04:47 PST — 1985 crosswalk witnesses: 85-only copies and spec-derived legal-form tests (PB4696)

Measured on this tree before: crosswalk owed {'open': 3624, 'unenumerated': 6, 'unsubsumed': 1780}; after: {'open': 3624, 'unenumerated': 6, 'unsubsumed': 912}. The owner's quoted 3039 did not reproduce on main 269d4c902f.

Mechanisms:
- 85-only copies (`w85_<source id>`, `accept: [85]`) of shared-test cases whose row sits in a 1985 band, each with a note quoting the 1985 rows; PROGRAM-IDs made unique; expected output is the source test's, which is spec-derived. Copies that read a critical I-O status and go on (7) are not portable witnesses and were deleted.
- Authored, spec-derived tests (output derived from specs/ANSI_COBOL_1985.md, cite-checked) for CALL formats, SEARCH, SUBTRACT, SORT/MERGE collating (STANDARD-1 fixed with the PB6853 idiom), INITIALIZE, subscripting, PICTURE, OCCURS and PERFORM legal forms, and the FUNCTION cases for 1989-AR-A.2.38.3-1, A.2.22.3-1 and A.2.44.3-1. Numeric items are shown through numeric-edited fields (portability lint).
- `1985-GR-VII_4_3_4-12` and `pb6965-reversed-line-delimited-85` stay `portable: unverified`: whether REVERSED applies is decided by the storage medium (§1985:VII.4.3.4 GR10), so PB6897 and PB6965 withdrew them, and row 1985-GR-VII.4.3.4-12 stays owed. The generator now refuses a test whose note carries `kb/Work PB<n>: NOT PORTABLE.` without the mark, so a clearing (`clear.py` over a folder, an edit) cannot put a withdrawn test back (branch review R1-1).
- Harness: `generate.py` `repository_inputs` judged an older edition's derivation as if the row had a verdict of its own, so a chained (KEPT) 1985 row with a standing derivation read `verdict-does-not-resolve` and was owed. It now asks `lineage.own_derivation_stands`, the one predicate the inventory view uses (17 rows, e.g. 1985-GR-VII.4.3.4-22).
- status-reads/85.json re-recorded (1088 tests; none 960, use-ends-run 128).

Verification: `generate.py --check` GREEN (11894 tests).

