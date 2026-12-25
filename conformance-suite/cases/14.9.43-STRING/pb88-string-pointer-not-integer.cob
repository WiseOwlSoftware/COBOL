      *>--- conformance-case
      *> id: pb88-string-pointer-not-integer
      *> rules: [SR-14.9.43.3-7, 2014-SR-14.9.39.2-7,
      *>    2002-SR-14.8.39.2-6, 1985-SR-VI.6.25.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb88-string-pointer-not-integer-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR7. The pointer of the marked STRING statement
      *> is numeric and large enough for 1 plus the size of the
      *> receiver, 11, and it is not an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(10).
       01 P PIC 99V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO R
<<         STRING "AB" DELIMITED SIZE INTO R WITH POINTER P.
           DISPLAY R.
           STOP RUN.
