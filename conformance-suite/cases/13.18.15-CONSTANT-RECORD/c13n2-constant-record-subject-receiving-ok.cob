      *>--- conformance-case
      *> id: c13n2-constant-record-subject-receiving-ok
      *> rules: [SR-13.18.15.3-2, 2014-SR-13.18.15.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of c13n2-constant-record-subject-receiving: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2AF9D9555.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CG CONSTANT RECORD.
          05 CN PIC X(3) VALUE "old".
       01 W PIC X(3) VALUE "new".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CG TO W
           DISPLAY "DONE"
           STOP RUN.
