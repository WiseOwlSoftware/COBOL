      *>--- conformance-case
      *> id: occurs-dynamic-table-level-01
      *> rules: [SR-13.18.38.3-1, 2014-SR-13.18.38.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: occurs-dynamic-table-rules-kept
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR1, for a table of format 4: "The OCCURS
      *> clause shall not be specified in a data description entry
      *> that:" a) "Has a level-number of 01, 66, 77, or 88". R0 is
      *> of level 01.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF4A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  R0 PIC X
               OCCURS DYNAMIC TO 3.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
