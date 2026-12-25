      *>--- conformance-case
      *> id: suite02_value_from_without_to
      *> rules: [2002-GR-13.16.61.3-14]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR14: "If the TO phrase is not specified,
      *> it is as if the TO phrase were specified with each
      *> subscript-2 as the maximum number of occurrences of the
      *> table associated with each corresponding subscript-1." The
      *> literals M and N start at the second of four elements and
      *> are used again up to the fourth one: M, N, M.
      *> A compiler that stops after the last literal does not give
      *> the fourth element the value M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02VFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  T PIC X OCCURS 4 VALUE "M" "N" FROM (2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T (2) T (3) T (4)
           STOP RUN.
