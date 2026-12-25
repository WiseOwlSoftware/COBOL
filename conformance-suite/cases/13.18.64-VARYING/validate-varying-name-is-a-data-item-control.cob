      *>--- conformance-case
      *> id: validate-varying-name-is-a-data-item-control
      *> rules: [SR-13.18.64.3-2, 2014-SR-13.18.64.2-2,
      *>    2002-SR-13.16.62.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR2 (§2014:13.18.64.2 and §2002:13.16.62.2
      *> likewise): "Data-name-1 shall not be defined elsewhere in the
      *> source element"
      *> The control of validate-varying-name-is-a-data-item: the data
      *> item of the program has another name. VARYING is an obsolete
      *> element at 2023, so its place is marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503VE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K2 PIC 9 VALUE 7.
       01  REC.
<<         05  T PIC 9 OCCURS 3 VARYING K.
       PROCEDURE DIVISION.
       M-PARA.
           MOVE "123" TO REC
           VALIDATE REC
           DISPLAY "VALIDATED " REC
           STOP RUN.
