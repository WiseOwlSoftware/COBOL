      *>--- conformance-case
      *> id: renames_with_a_variable_table_after_the_range
      *> rules: [SR-13.18.45.3-8, 2014-SR-13.18.45.2-8,
      *>    2002-SR-13.16.43.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.43.2 SR7 (§2014:13.18.45.2 SR8, §2023:13.18.45.3
      *> SR8): "None of the items within the range, including
      *> data-name-2 and data-name-3, if specified, shall be" a
      *> variable-occurrence data item, among others. T is one, and it
      *> follows the range A through B, so the entry is legal and X is
      *> the four characters of A and B. A compiler that looks for the
      *> forbidden items in the whole record refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M30RVT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
           05  A PIC X(2) VALUE "AB".
           05  B PIC X(2) VALUE "CD".
           05  T PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       66  X RENAMES A THRU B.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "Z" TO T (1)
           DISPLAY X
           STOP RUN.
