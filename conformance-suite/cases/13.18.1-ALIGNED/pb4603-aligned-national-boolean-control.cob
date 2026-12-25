      *>--- conformance-case
      *> id: pb4603-aligned-national-boolean-control
      *> rules: [SR-13.18.1.3-1, 2014-SR-13.18.1.2-1,
      *>    2002-SR-13.16.1.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb4603-aligned-national-boolean: the same
      *> boolean item with usage bit, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4603NBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC 1(4) USAGE BIT ALIGNED.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
