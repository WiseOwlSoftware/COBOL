      *>--- conformance-case
      *> id: validate-varying-name-is-a-data-item
      *> rules: [SR-13.18.64.3-2, 2014-SR-13.18.64.2-2,
      *>    2002-SR-13.16.62.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: validate-varying-name-is-a-data-item-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR2 (§2014:13.18.64.2 and §2002:13.16.62.2
      *> likewise): "Data-name-1 shall not be defined elsewhere in the
      *> source element"
      *> K is data-name-1 of the VARYING clause of a data description
      *> entry and also a data item of the program. Fails if the rule
      *> is checked in the report section alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503VD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 7.
       01  REC.
<<         05  T PIC 9 OCCURS 3 VARYING K.
       PROCEDURE DIVISION.
       M-PARA.
           MOVE "123" TO REC
           VALIDATE REC
           DISPLAY "VALIDATED " REC
           STOP RUN.
