      *>--- conformance-case
      *> id: table-value-to-too-many-subscripts
      *> rules: [SR-13.18.63.3-21, 2014-SR-13.18.63.2-18,
      *>    2002-SR-13.16.61.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: table-value-subscripts-of-each-level-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR21 (§2002:13.16.61.2 SR17, §2014:13.18.63.2
      *> SR18): "If the TO phrase is specified, there shall be one
      *> subscript-2 specified for each OCCURS clause for the subject
      *> of the entry or superordinate to that entry"; "Each instance
      *> of subscript-2 shall not exceed the maximum number of
      *> occurrences specified in the OCCURS clause associated with
      *> that instance."
      *> T3 has one OCCURS clause and the TO phrase two subscripts. A
      *> compiler that refuses only too few accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  T1 PIC X OCCURS 4 VALUE "A" FROM (1).
       01  G2.
           05  R2 OCCURS 5.
               10  T2 PIC X OCCURS 3 VALUE "B" FROM (4 1).
       01  G3.
<<         05  T3 PIC X OCCURS 3 VALUE "C" FROM (1) TO (1 2).
       01  G4.
           05  R4 OCCURS 5.
             10  T4 PIC X OCCURS 3 VALUE "D" FROM (1 1) TO (4 2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T1 (1) T1 (4).
           DISPLAY T2 (4 1) T2 (5 3).
           DISPLAY T3 (1) T3 (2).
           DISPLAY T4 (1 1) T4 (4 2).
           STOP RUN.
