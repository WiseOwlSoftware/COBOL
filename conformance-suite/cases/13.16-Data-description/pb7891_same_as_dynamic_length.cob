      *>--- conformance-case
      *> id: pb7891_same_as_dynamic_length
      *> rules: [SR-13.16.3-18, 2014-SR-13.16.2-18,
      *>    GR-13.18.49.4-1, 2014-GR-13.18.49.3-1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891, the legal neighbour of
      *> pb7891-occurs-same-as-dynamic-length: C writes no other
      *> clause, and a table of groups may hold it.
      *> DERIVATION: C has the length of what it receives
      *> (§2023:8.5.1.10.4), at most 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7891G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X DYNAMIC LENGTH LIMIT 9.
       01 G.
          05 T OCCURS 2.
             10 C SAME AS A.
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "abc" TO C (1)
           MOVE "0123456789" TO C (2)
           MOVE FUNCTION LENGTH(C (1)) TO N
           DISPLAY "[" C (1) "] " N
           MOVE FUNCTION LENGTH(C (2)) TO N
           DISPLAY "[" C (2) "] " N
           STOP RUN.
