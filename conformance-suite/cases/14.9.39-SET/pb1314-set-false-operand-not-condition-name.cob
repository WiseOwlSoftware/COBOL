      *>--- conformance-case
      *> id: pb1314-set-false-operand-not-condition-name
      *> rules: [SR-14.9.39.3-6, 2014-SR-14.9.35.2-6,
      *>    2002-SR-14.8.35.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1314-set-false-operand-not-condition-name-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR6 (§2014:14.9.35.2 SR6, §2002:14.8.35.2
      *> SR6): "Condition-name-1 shall be associated with a conditional
      *> variable." The marked statement has two groups. V-ON of the
      *> first is a condition-name. U of the second is a numeric data
      *> item and no condition-name. Fails if only the first group is
      *> checked. (WiseOwl quotes the phrase of the second group, U TO
      *> FALSE: kb/Work PB1314.)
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
<<         SET V-ON TO TRUE U TO FALSE
           IF V = 1 AND U = 0 DISPLAY "SET" END-IF
           STOP RUN.
