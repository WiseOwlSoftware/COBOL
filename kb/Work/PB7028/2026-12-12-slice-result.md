## 2026-12-12 - twenty-seven 85-only witnesses; what the slice still owes

Measured on the combined branch (`origin/suite85-slices-1`, after merging it): the slice's share was rows 64 (+26 residue), points 17, NIST 828.
This landing adds 27 accepted, portable, 85-only tests (the first seven are the earlier addendum's; the 20 new ones are in the folders
`III@1985-section-preamble`, `IV.2.1@`, `IV.4.2@`, `IV.4.2.2.1.1@`, `IV.4.2.2.1@`, `IV.4.2.2.2@`, `IV.4.3@`, `IV.4.3.2@`, `IV.4.3.8@`,
`IV.4.3.8.2@`, `IV.4.3.8.3@`, `IV.4.3.8.4@`, `IV.4.3.8.5@`, `IV.4@`, `IV.6.1@`, `IV.6.4.1@`, `IV.6.4.2.1.1@`, `IV.6.4.2.3@`, `IV.7@`, `IV.8@`).
`suite_slices.py PB7028` now reads rows 3, points 17, NIST 175 (from rows 64, points 17, NIST 828).

What remains, and why it is not a test to write:

1. **Three rows, 175 NIST units: the library-name rows** (`1985-SR-IV.4.2.2.1.1-L2.7`, `1985-GR-IV.4.2.2.1.1-9`, `1985-SR-IV.4.3.8.1-L2.7`).
   A test of a library-name needs the library text in a library folder (`COPY TXT OF LIB`); the generator refuses `files: [LIB/TXT.cpy]` in
   `cases/` ("a declared file lies beside the test (a WiseOwl test's library text may lie in a library folder)"), because where a library's text
   is found is the implementor's. A `cases/` test of these three rows was written, ran PASS on WiseOwl and was refused by the generator, so it was
   withdrawn. The rows need a design decision: either the generator lets a `cases/` test declare library folders (the location a determination), or
   the rows become determinations. The 175 units (NC207A 80, NC206A 53, NC208A 24, NC246A 12, NC218A 3, NC252A 3) all map to the rows of 4.3.8.1
   (the qualification rows) and wait on that decision.
2. **The 17 points** (FMT IV.4.3.8.2.2 11, IV.4.3.8.4.2 4, IV.4.3.8.3.2 1, IV.4.3.8.5.2 1) are shown by `pb7028_subscript_forms_85`,
   `pb7028_reference_modifier_forms_85`, `pb7028_function_identifier_85` and `pb7028_identifier_forms_85` and credited by none: `Catalog.credit
   ("dataReference", tokens)` returns no IV.4.3.8.2.2 point for `id ( int )`, `id ( id )` and `id ( id + int )` (a one-subscript reference) and
   credits that row only for `id ( id int )`; the functionCall frame is not a frame of IV.4.3.8.4.2, so a reference-modified function never
   credits its `FUNCTION ...(+)` points. A coverage.py / formats defect, reported for a note; the points stay owed and no test was bent.
3. **The NIST behaviour read** (step 4 of the method: read each unit's expected value against the tests of its rows) was not done for the 653
   units whose rows are now all cleared; they are subsumed row-level only (`crosswalk.py --check` GREEN).
