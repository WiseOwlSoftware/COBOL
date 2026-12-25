      *>--- conformance-case
      *> id: pb1314-set-false-operand-not-condition-name-control
      *> rules: [SR-14.9.39.3-6, 2014-SR-14.9.35.2-6,
      *>    2002-SR-14.8.35.2-6, SR-14.9.39.3-7, 2014-SR-14.9.35.2-7,
      *>    2002-SR-14.8.35.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb1314-set-false-operand-not-condition-name: the
      *> second group names a condition-name of another conditional
      *> variable. V becomes 1 and U becomes 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1314NF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9 VALUE 5.
          88 V-ON VALUE 1.
       01 U PIC 9 VALUE 5.
          88 U-ON VALUE 1 WHEN SET TO FALSE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SET V-ON TO TRUE U-ON TO FALSE
           IF V = 1 AND U = 0 DISPLAY "SET" END-IF
           STOP RUN.
