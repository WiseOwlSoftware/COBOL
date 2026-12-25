      *>--- conformance-case
      *> id: content-entry-values-is-valid-control
      *> rules: [SR-13.18.63.3-39, 2014-SR-13.18.63.2-32,
      *>    2002-SR-13.16.61.2-29]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of content-entry-values-is-valid: the same
      *> program without the violation. VALUES is written with ARE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CEVALSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY PIC 99.
<<           88 VALUES 1 THRU 50 ARE VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
