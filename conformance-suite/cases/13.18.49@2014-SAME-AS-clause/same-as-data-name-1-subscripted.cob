      *>--- conformance-case
      *> id: same-as-data-name-1-subscripted
      *> rules: [2014-SR-13.18.49.2-1]
      *> flag: {kind: syntax, at: [2014]}
      *> control: same_as_unsubscripted_outside_a_table
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR1: "Data-name-1 shall not be subject to any
      *> OCCURS clauses."
      *> Data-name-1 is written with a subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5S010.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB PIC X(3).
       01  TT.
           05  TG OCCURS 2 TIMES.
               10  TA PIC X(3).
<<     01  C1 SAME AS TA (2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO C1
           DISPLAY C1
           STOP RUN.
