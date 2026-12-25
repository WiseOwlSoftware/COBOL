      *>--- conformance-case
      *> id: pb5577-validate-varying-from-own-counter
      *> rules: [SR-13.18.64.3-3, 2014-SR-13.18.64.2-3,
      *>    2002-SR-13.16.62.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5577-validate-varying-from-own-counter-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR3 (§2014:13.18.64.2 and §2002:13.16.62.2
      *> likewise): "Data-name-1 shall not be referenced in
      *> arithmetic-expression-1 of the same VARYING clause, but may be
      *> referenced in arithmetic-expression-2 of the same VARYING
      *> clause"
      *> FROM M + 1 names M itself, in a data description entry. Fails
      *> if the rule is checked in the report section alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577V3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
<<         05  ROW   OCCURS 2 VARYING M FROM M + 1.
               10  T PIC 9.
       PROCEDURE DIVISION.
       M-PARA.
           MOVE "12" TO REC
           VALIDATE REC
           DISPLAY "VALIDATED " REC
           STOP RUN.
