      *>--- conformance-case
      *> id: pb5577-validate-varying-from-own-counter-control
      *> rules: [SR-13.18.64.3-3, 2014-SR-13.18.64.2-3,
      *>    2002-SR-13.16.62.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR3 (§2014:13.18.64.2 and §2002:13.16.62.2
      *> likewise): "Data-name-1 shall not be referenced in
      *> arithmetic-expression-1 of the same VARYING clause, but may be
      *> referenced in arithmetic-expression-2 of the same VARYING
      *> clause"
      *> The control of pb5577-validate-varying-from-own-counter: M
      *> stands in the BY phrase. VARYING is an obsolete element at
      *> 2023, so its place is marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503VI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
<<         05  ROW   OCCURS 2 VARYING M FROM 1 BY M.
               10  T PIC 9.
       PROCEDURE DIVISION.
       M-PARA.
           MOVE "12" TO REC
           VALIDATE REC
           DISPLAY "VALIDATED " REC
           STOP RUN.
