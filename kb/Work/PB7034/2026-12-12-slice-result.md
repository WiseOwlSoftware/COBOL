# PB7034 slice result (2026-12-12): rows 0, NIST 0, points 23 held by three limits

`partition.py` reads this slice at `rows 0 {} (+2 residue rows of PB7024) - points 23 - NIST 0` after 15 accepted 85-only tests in the
`conformance-suite/cases/XIII.*@1985-*` folders (`pb7034_*_85`). `suite_status.py --edition 85`: rows 682 to 589, points 1006 to
856, NIST 3935 to 3932 (the share of this slice; the rest are other slices').

The 23 points left are not credited by any legal, portable program:

- 10 `omit` points of an alternative inside an omitted bracket (XIII.2.3.2 AREA and AREAS; XIII.3.5.2 and XIII.3.8.2 LIMIT IS,
  LIMITS ARE, LINE, LINES): the matcher cannot credit them, kb/Work PB7093.
- 6 points of the RESET phrase of XIII.3.9.2 format 3, which the catalog tree places outside the SUM alternative, kb/Work PB7094.
- 7 points of the VALUE OF clause of XIII.3.2.2: its implementor-name has no portable spelling, so no test that is portable by the
  lint of design section 3.3 can write it (a test that names an implementor's name would carry `portable: unverified`).

The note stays open for them: it closes when PB7093 and PB7094 land and the VALUE OF points are decided (a recorded decision note
that a point only an implementor-name can show is held, or a catalog change that removes them).
