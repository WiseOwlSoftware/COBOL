      *>--- conformance-case
      *> id: pb7868-renames-thru-condition-name-ok
      *> rules: [SR-13.18.45.3-5, 2014-SR-13.18.45.2-5,
      *>    2002-SR-13.16.43.2-5,
      *>    1985-SR-VI.5.11.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb7868-renames-thru-condition-name: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2E112573C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2) VALUE "ab".
             88 AON VALUE "ON".
          05 B PIC X(2) VALUE "cd".
       66 R1 RENAMES B.
       66 R2 RENAMES A THRU B.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY R1.
           STOP RUN.
