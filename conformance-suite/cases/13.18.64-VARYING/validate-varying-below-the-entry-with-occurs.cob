      *>--- conformance-case
      *> id: validate-varying-below-the-entry-with-occurs
      *> rules: [SR-13.18.64.3-1, 2014-SR-13.18.64.2-1,
      *>    2002-SR-13.16.62.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: validate-varying-below-the-entry-with-occurs-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR1 (§2014:13.18.64.2 and §2002:13.16.62.2
      *> likewise): "The entry containing the VARYING clause shall also
      *> contain an OCCURS clause"
      *> B is an item of a table, but the OCCURS clause stands in the
      *> entry of its group O, not in the entry that contains VARYING.
      *> Fails if a compiler asks whether the item is subject to an
      *> OCCURS clause, not whether its entry contains one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503VB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  O OCCURS 2.
<<             10  B PIC 9 VARYING I.
       PROCEDURE DIVISION.
       M-PARA.
           MOVE "12" TO REC
           VALIDATE REC
           DISPLAY "VALIDATED " REC
           STOP RUN.
