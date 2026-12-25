      *>--- conformance-case
      *> id: 2014-FMT-13_18_63_1-control
      *> rules: [SR-13.18.63.3-33, 2014-SR-13.18.63.2-28,
      *>    2002-SR-13.16.61.2-25, 2014-FMT-13.18.63.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-FMT-13_18_63_1: the two literals stand in
      *> an entry of level 88.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52L88C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC X VALUE "A".
          88 B-AB VALUE "A" "B".
       PROCEDURE DIVISION.
       MAIN-P.
           IF B-AB DISPLAY "DONE" END-IF
           STOP RUN.
