      *>--- conformance-case
      *> id: pb5577-content-entry-descending-ok
      *> rules: [SR-13.18.63.3-38, SR-13.18.63.3-36,
      *>    2014-SR-13.18.63.2-31, 2002-SR-13.16.61.2-28]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of pb5577-content-entry-descending: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2683CDB01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY      PIC 99.
<<           88 VALUES 1 THRU 50 VALID.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
