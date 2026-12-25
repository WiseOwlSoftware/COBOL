      *>--- conformance-case
      *> id: pb5577-valid-and-invalid-ok
      *> rules: [SR-13.18.63.3-37, 2014-SR-13.18.63.2-30,
      *>    2002-SR-13.16.61.2-27]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of pb5577-valid-and-invalid: the same program without
      *> the violation, accepted.
      *> The marked lines: the two entries, each under its own
      *> conditional variable, where the rule allows them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2E497A739.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY      PIC 99.
<<           88 VALUES 1 THRU 50 VALID.
          05 Q2       PIC 99.
<<           88 VALUE 13 INVALID.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
