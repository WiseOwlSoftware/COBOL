      *>--- conformance-case
      *> id: value-from-without-to-in-two-dimensions
      *> rules: [2002-GR-13.16.61.3-14, 2014-GR-13.18.63.3-14,
      *>    GR-13.18.63.4-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR14: "If the TO phrase is not specified, it
      *> is as if the TO phrase were specified with each subscript-2 as
      *> the maximum number of occurrences of the table associated with
      *> each corresponding subscript-1." (§2014:13.18.63.3 GR14 and
      *> §2023:13.18.63.4 GR14 say the same.)
      *> FROM (1 2) alone is FROM (1 2) TO (2 3), so the literals M and
      *> N are used for the five elements (1 2), (1 3), (2 1), (2 2) and
      *> (2 3): M, N, M, N, M. The first element has no initial value
      *> and is not displayed.
      *> A compiler that takes the maximum of one dimension only gives
      *> no value to the second row.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALF2D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A OCCURS 2.
               10  B PIC X OCCURS 3 VALUE "M" "N" FROM (1 2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY B (1 2) B (1 3) B (2 1) B (2 2) B (2 3)
           STOP RUN.
