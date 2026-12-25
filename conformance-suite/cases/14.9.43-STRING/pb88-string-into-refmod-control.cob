      *>--- conformance-case
      *> id: pb88-string-into-refmod-control
      *> rules: [SR-14.9.43.3-4, 2014-SR-14.9.39.2-4,
      *>    2002-SR-14.8.39.2-3, 1985-SR-VI.6.25.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb88-string-into-refmod: identifier-3 is not
      *> reference-modified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO R
           STRING "AB" DELIMITED SIZE INTO R.
           DISPLAY R.
           STOP RUN.
