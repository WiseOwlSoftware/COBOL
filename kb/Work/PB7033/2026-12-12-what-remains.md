# PB7033 addendum, 2026-12-12: what the slice still owes after 23 tests

Partition line at this branch's head (`python E:/COBOL-coord/scratch/op1985/k/partition.py <worktree>`):

    rows 3 {'wiseowl-tree-only': 3} (+14 residue rows of PB7024) · points 75 (+19 of PB7026) · NIST 0 units + 1 unenumerated ['OBIC3A:333']

The slice started at rows 74, points 174, NIST 74 units + 1 unenumerated. The note stays `open`: its Exit (`rows 0 · points 0 · NIST 0`) does not hold. What is left, each with its reason:

1. **Rows 1985-SR-X.1.3.8-L2.1, -L2.2, -p3 (library-name and text-name, wiseowl-tree-only).** The rule lets a program reference a library-name or text-name "provided that the compiling system supports the associated library or other system"; where a library lives is the implementor's choice, so a test of a positive reference is valid only for a tree that defines its library and cannot be portable. These three rows need a ruling (keep as tree-only witnesses with a `wiseowl/` tree test, or record them as implementor-defined with a determination); no workaround is written.
2. **NIST site OBIC3A:333** (`MOVE PARAGRAPH-NAME TO PAR-NAME`, the reporting routine of CCVS's own print subprogram): `crosswalk.py` has no disposition for an `unenumerated` site (NC107A, NC210A and DB105A carry the same kind), so the site is owed for ever. The paragraph names it prints are the literals of its caller IC220A, which are units of IC220A, already mapped. The tool needs a disposition (an adjudicated `excluded: ccvs-scaffolding` entry for a site) before this can be settled.
3. **Points, 75 owed in this slice** (`suite_status.py --edition 85` reads the whole suite: 862):
   - X.4.2.2 f1/f2 `DEPENDING ON` (written and omitted, `ON` written and omitted), X.4.2.2 f3 (18 points) and XI.3.2.2 `DEPENDING ON`/`ON`: in the catalog's tree for the RECORD clause the `DEPENDING [ON] data-name-1` phrase is a sibling alternative of the `VARYING` and `CONTAINS` forms, not the tail of the VARYING form, so the points can be credited only by `RECORD DEPENDING ON x`, which the printed format does not admit. The printed format (§1985:X.4.2.2, specs/ANSI_COBOL_1985.md line 8377) draws `[DEPENDING ON data-name-1]` under the VARYING form: the defect is in the format tree the catalog holds, not a missing test.
   - X.4.3.2 (38 points): the catalog's tree for the OCCURS clause lists the two OCCURS forms in sequence under one optional bracket (a level-01 format that cannot carry OCCURS), so the KEY, INDEXED BY, TIMES, DEPENDING ON points cannot be reached by a legal entry.
   - X.4.4.2 `omit LIMIT IS`, `omit LIMITS ARE`, `omit LINE`, `omit LINES` (4), XI.2.4.2 `omit SAME+RECORD+SORT#2` (1), X.2.3.1 `source-program` rep/written (2, a node the matcher never frames for a batch of source programs).
   Each point was tried with the forms the printed format admits; the tests that came closest are pb7033_fd_forms_85, pb7033_dd_forms_85, pb7033_sd_record_forms_85 and pb7033_rd_forms_85.
