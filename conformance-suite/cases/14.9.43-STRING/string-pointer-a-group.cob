      *>--- conformance-case
      *> id: string-pointer-a-group
      *> rules: [SR-14.9.43.3-7, 2014-SR-14.9.39.2-7,
      *>    2002-SR-14.8.39.2-6, 1985-SR-VI.6.25.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb88-string-pointer-not-integer-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR7: identifier-4 "shall be described as an
      *> elementary numeric integer data item of sufficient size to
      *> contain a value equal to 1 plus the size of the data item
      *> referenced by identifier-3". P is a group item. The one item in
      *> it is numeric, an integer and large enough.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRPTRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(10).
       01 P.
          05 P1 PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO R
<<         STRING "AB" DELIMITED SIZE INTO R WITH POINTER P.
           DISPLAY R.
           STOP RUN.
