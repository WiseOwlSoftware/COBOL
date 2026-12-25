      *>--- conformance-case
      *> id: occurs-dynamic-table-index-in-a-move
      *> rules: [SR-13.18.38.3-7, 2014-SR-13.18.38.2-7]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: occurs-dynamic-table-rules-kept
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR7, for a table of format 4: "Index-name-1
      *> may be specified only in the following contexts": a
      *> subscript, the VARYING phrase of PERFORM and of SEARCH, the
      *> SET statement and a relation condition. IX is an operand of
      *> a MOVE statement.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF4J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M PIC 9.
       01  R9.
           05  T9 OCCURS DYNAMIC TO 3 INDEXED IX.
               10  K9 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
<<         MOVE IX TO M
           DISPLAY "OK"
           STOP RUN.
