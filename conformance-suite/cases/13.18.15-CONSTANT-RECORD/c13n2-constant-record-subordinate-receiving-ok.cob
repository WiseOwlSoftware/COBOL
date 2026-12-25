      *>--- conformance-case
      *> id: c13n2-constant-record-subordinate-receiving-ok
      *> rules: [SR-13.18.15.3-2, 2014-SR-13.18.15.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of c13n2-constant-record-subordinate-receiving: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2C169C3BF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
          05 CN PIC 9(4) VALUE 7.
       01 W PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CN TO W
           DISPLAY "DONE"
           STOP RUN.
