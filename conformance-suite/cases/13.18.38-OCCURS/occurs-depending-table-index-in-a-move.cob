      *>--- conformance-case
      *> id: occurs-depending-table-index-in-a-move
      *> rules: [SR-13.18.38.3-7, 2014-SR-13.18.38.2-7,
      *>    2002-SR-13.16.36.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: occurs-depending-table-rules-kept
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR7, for a table of format 2: "Index-name-1
      *> may be specified only in the following contexts": a
      *> subscript, the VARYING phrase of PERFORM and of SEARCH, the
      *> SET statement and a relation condition. IX is an operand of
      *> a MOVE statement.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF2J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  M PIC 9.
       01  R9.
           05  T9 OCCURS 1 TO 3 DEPENDING N INDEXED IX.
               10  K9 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
<<         MOVE IX TO M
           DISPLAY "OK"
           STOP RUN.
