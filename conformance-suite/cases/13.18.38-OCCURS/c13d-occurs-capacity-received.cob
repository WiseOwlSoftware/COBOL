      *>--- conformance-case
      *> id: c13d-occurs-capacity-received
      *> rules: [SR-13.18.38.3-32, 2014-SR-13.18.38.2-32]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-occurs-capacity-received-control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR32: data-name-3 shall not be a receiving
      *> item, except as the operand of a variable-table SET
      *> statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D425.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 9.
       PROCEDURE DIVISION.
<<         MOVE 3 TO C
           DISPLAY "OK"
           STOP RUN.
