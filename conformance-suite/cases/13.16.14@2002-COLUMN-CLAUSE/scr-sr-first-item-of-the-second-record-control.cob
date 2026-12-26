      *>--- conformance-case
      *> id: scr-sr-first-item-of-the-second-record-control
      *> rules: [2002-SR-13.16.14.2-13, 2014-SR-13.18.14.2-13,
      *>    SR-13.18.14.3-13, 2002-SR-13.16.33.2-13,
      *>    2014-SR-13.18.35.2-13, SR-13.18.35.3-13]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> The control of the tests
      *> scr-sr-column-plus-on-the-first-item-of-the-second-record and
      *> scr-sr-line-plus-on-the-first-item-of-the-second-record: the
      *> same program without the PLUS phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRX2RK.
       DATA DIVISION.
       SCREEN SECTION.
       01  S1.
           05  LINE 1 COLUMN 1 VALUE "A".
       01  S2.
           05  LINE 2 COLUMN 1 VALUE "B".
           05  LINE 3 COLUMN 1 VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
