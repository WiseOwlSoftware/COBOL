      *>--- conformance-case
      *> id: same_as_item_outside_a_table
      *> rules: [SR-13.18.49.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR1: "Data-name-1 shall not be subject to any
      *> OCCURS clauses."
      *> The control of same-as-data-name-1-subject-to-occurs: the same
      *> program with the violation removed (data-name-1 is not subject
      *> to an OCCURS clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C205.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB PIC X(3).
       01 TT.
           05 TG OCCURS 2 TIMES.
               10 TA PIC X(3).
       01 C1 SAME AS TB.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO C1
           DISPLAY C1
           STOP RUN.
