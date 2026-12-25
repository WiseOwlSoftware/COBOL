      *>--- conformance-case
      *> id: pb88-string-pointer-not-integer-control
      *> rules: [SR-14.9.43.3-7, 2014-SR-14.9.39.2-7,
      *>    2002-SR-14.8.39.2-6, 1985-SR-VI.6.25.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb88-string-pointer-not-integer: identifier-4 is an
      *> integer data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(10).
       01 P PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO R
           STRING "AB" DELIMITED SIZE INTO R WITH POINTER P.
           DISPLAY R.
           STOP RUN.
