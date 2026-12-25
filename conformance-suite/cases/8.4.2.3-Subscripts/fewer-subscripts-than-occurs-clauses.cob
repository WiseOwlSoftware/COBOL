      *>--- conformance-case
      *> id: fewer-subscripts-than-occurs-clauses
      *> rules: [SR-8.4.2.3.3-3, 2014-SR-8.4.1.2.2-3,
      *>    2002-SR-8.4.1.2.2-3, 1985-SR-IV.4.3.8.2.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: fewer-subscripts-than-occurs-clauses-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.3.3 SR3 (§2002:8.4.1.2.2 SR3, §2014:8.4.1.2.2 SR3,
      *> §1985:IV.4.3.8.2.3 SR2): "the number of subscripts shall equal
      *> the number of OCCURS clauses in the description of the table
      *> element being referenced." Two OCCURS clauses describe the
      *> element B, and the reference has one subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEWSUBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VALUE PIC X(4) VALUE "WXYZ".
       01  T REDEFINES T-VALUE.
           05  A OCCURS 2 TIMES.
               10  B PIC X OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         DISPLAY B (2).
           STOP RUN.
