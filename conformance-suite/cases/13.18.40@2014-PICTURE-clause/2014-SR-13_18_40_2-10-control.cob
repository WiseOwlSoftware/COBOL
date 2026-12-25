      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-10-control
      *> rules: [2014-SR-13.18.40.2-10, SR-13.18.40.3-13,
      *>    2002-SR-13.16.38.2-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_40_2-10: the first comma is a
      *> period, here the grouping separator, so the decimal separator
      *> appears once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3506C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9.9,9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12,3 TO A.
           DISPLAY "[" A "]".
           STOP RUN.
