      *>--- conformance-case
      *> id: same-as-data-name-1-subject-to-occurs
      *> rules: [SR-13.18.49.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: same_as_item_outside_a_table
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR1: "Data-name-1 shall not be subject to any
      *> OCCURS clauses."
      *> TA is subordinate to an entry with an OCCURS clause, so it is
      *> subject to that clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N001.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB PIC X(3).
       01 TT.
           05 TG OCCURS 2 TIMES.
               10 TA PIC X(3).
<<     01 C1 SAME AS TA.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO C1
           DISPLAY C1
           STOP RUN.
