      *>--- conformance-case
      *> id: pb5577-value-is-invalid-at-non-88-ok
      *> rules: [SR-13.18.63.3-33, 2014-SR-13.18.63.2-28,
      *>    2002-SR-13.16.61.2-25]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of pb5577-value-is-invalid-at-non-88: the same program
      *> without the violation, accepted.
      *> The marked line: the same phrase stands in a condition-name
      *> entry, where the rule allows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C235115066.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-A PIC X VALUE "A".
<<           88 VALUE "A" IS INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
