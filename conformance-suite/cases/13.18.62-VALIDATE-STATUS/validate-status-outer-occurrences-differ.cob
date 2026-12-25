      *>--- conformance-case
      *> id: validate-status-outer-occurrences-differ
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>    2002-SR-13.16.60.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-GR-13_18_62_3-8
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7 (§2014:13.18.62.2 SR7, §2002:13.16.60.2
      *> SR6): "the number of occurrences specified in the
      *> corresponding OCCURS clauses shall be equal."
      *> Both items are subject to two OCCURS clauses. The inner ones
      *> have 3 occurrences each, the outer ones 4 and 2. A compiler
      *> that compares the innermost clauses only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSOUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  R OCCURS 4.
            10  T PIC 9 OCCURS 3.
       01  ST.
           05  SR OCCURS 2.
            10  M PIC X OCCURS 3
<<            VALIDATE-STATUS "E" WHEN ERROR FOR T.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE REC
           DISPLAY "OK"
           STOP RUN.
