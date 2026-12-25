      *>--- conformance-case
      *> id: pb5577-content-entry-connective-control
      *> rules: [SR-13.18.63.3-39, 2014-SR-13.18.63.2-32,
      *>    2002-SR-13.16.61.2-29]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of pb5577-content-entry-connective: the same
      *> program without the violation. VALUE is written with IS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY PIC 99.
<<           88 VALUE 1 THRU 50 IS VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
