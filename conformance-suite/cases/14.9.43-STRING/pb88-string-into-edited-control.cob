      *>--- conformance-case
      *> id: pb88-string-into-edited-control
      *> rules: [SR-14.9.43.3-5, 2002-SR-14.8.39.2-4,
      *>    2014-SR-14.9.39.2-5, 1985-SR-VI.6.25.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb88-string-into-edited: identifier-3 is not an
      *> edited data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           STRING "1" DELIMITED SIZE INTO E.
           DISPLAY "DONE".
           STOP RUN.
