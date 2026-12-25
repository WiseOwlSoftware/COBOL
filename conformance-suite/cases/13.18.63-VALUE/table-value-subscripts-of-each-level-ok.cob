      *>--- conformance-case
      *> id: table-value-subscripts-of-each-level-ok
      *> rules: [SR-13.18.63.3-20, 2014-SR-13.18.63.2-17,
      *>    2002-SR-13.16.61.2-16, SR-13.18.63.3-21,
      *>    2014-SR-13.18.63.2-18, 2002-SR-13.16.61.2-17]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of table-value-from-too-many-subscripts,
      *> table-value-from-second-subscript-too-large,
      *> table-value-to-too-many-subscripts and
      *> table-value-to-second-subscript-too-large: a subscript for
      *> each OCCURS clause, none above the maximum of its own clause.
      *> The 4 of FROM (4 1) and TO (4 2) is within the 5 of the outer
      *> table and would not be within the 3 of the inner one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  T1 PIC X OCCURS 4 VALUE "A" FROM (1).
       01  G2.
           05  R2 OCCURS 5.
               10  T2 PIC X OCCURS 3 VALUE "B" FROM (4 1).
       01  G3.
           05  T3 PIC X OCCURS 3 VALUE "C" FROM (1) TO (2).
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
