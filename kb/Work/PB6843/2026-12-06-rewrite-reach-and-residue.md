# PB6843 addendum 2026-12-06: what the fix cleared and what stays

Of the 58 tests of PB6842 and PB6843 (counted at this head by `grep -l "portable: unverified"` over the 58 paths), 39 cleared (rewritten and proved by `rewrite.py`'s run, hand-rewritten with a header, or lint-cleared by the qualified lookup) and 19 stay `portable: unverified`, each for a recorded reason:

| kind | tests | which |
|---|---|---|
| value-observing, tool shape left | 3 | pb1153_counter_register_character_image, pb5787-linage-counter-nearest-container-1985 (LINAGE inside a container), 1985-GR-XII_1_1-p1 (the operand arrives by COPY expansion) |
| representation (the point is the item's own printed form: blank against zero, sign position, a character image, a debug line, a category) | 14 | pb3563, pb992, pb1128, pb5852, pb5790, pb5191, pb535, pb803, g85_f08_06, g85_f09_02, pb873, pb5793, 1985-GR-XV_1_2-p2, pb5296 |
| float (a float usage has no PICTURE, so no edited view) | 2 | float_intrinsic, pb420_initialize_float_receiver_85 |

Each representation test needs a portable witness written beside it, and the old test stays as a Wise Owl-tree witness.

`suite_status.py --edition 85`: before (stated at origin/main 28304f07b2) `rows 782 · points 1006 · NIST 6660`; after (this branch) `rows 753 · points 1006 · NIST 6649 · second compiler 0 · transcription 0`. GnuCOBOL 3.2 at -std=cobol85 over the 39 changed tests: PASS 24, FAIL 15; the 15 are tests with a recorded cause or a new row for the 18 outside the measured population (baseline written with `config.write_baseline`).
