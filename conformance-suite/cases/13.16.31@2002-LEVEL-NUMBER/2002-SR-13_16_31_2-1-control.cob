      *>--- conformance-case
      *> id: 2002-SR-13_16_31_2-1-control
      *> rules: [2002-SR-13.16.31.2-1, 2014-SR-13.18.33.2-1,
      *>    SR-13.18.33.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-13_16_31_2-1: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "A".
<<     01 WS-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
