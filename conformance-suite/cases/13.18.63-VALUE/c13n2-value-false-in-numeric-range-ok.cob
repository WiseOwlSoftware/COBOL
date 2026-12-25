      *>--- conformance-case
      *> id: c13n2-value-false-in-numeric-range-ok
      *> rules: [SR-13.18.63.3-27, 2014-SR-13.18.63.2-22,
      *>    2002-SR-13.16.61.2-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-false-in-numeric-range: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2A9CA3710.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CV PIC 9 VALUE 1.
          88 CN VALUE 1 THRU 3 WHEN SET TO FALSE IS 7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
