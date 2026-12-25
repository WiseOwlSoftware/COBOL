      *>--- conformance-case
      *> id: suite02-index-name-as-move-receiver
      *> rules: [2002-GR-13.16.36.3-2, 2014-GR-13.18.38.3-2,
      *>    GR-13.18.38.4-2, 2002-SR-13.16.36.2-7,
      *>    2014-SR-13.18.38.2-7, SR-13.18.38.3-7]
      *> flag: {kind: syntax, at: {from: 2002}, why: "an index-name
      *>    as the receiving operand of a MOVE statement is visible in
      *>    the source text"}
      *> control: suite02_index_name_set
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR2 (§2014:13.18.38.3 GR2,
      *> §2002:13.16.36.3 GR2): "An index may be modified only by a
      *> PERFORM VARYING statement, a SEARCH statement, and a SET
      *> statement." The MOVE statement modifies the index IX.
      *> §2023:13.18.38.3 SR7 forbids the same text: an index-name
      *> is no operand of a MOVE statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02IXM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  T PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO R
<<         MOVE 2 TO IX
           DISPLAY T (IX)
           STOP RUN.
