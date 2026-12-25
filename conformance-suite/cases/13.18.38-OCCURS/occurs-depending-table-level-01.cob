      *>--- conformance-case
      *> id: occurs-depending-table-level-01
      *> rules: [SR-13.18.38.3-1, 2014-SR-13.18.38.2-1,
      *>    2002-SR-13.16.36.2-1, 1985-SR-VI.5.8.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-depending-table-rules-kept
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR1, for a table of format 2: "The OCCURS
      *> clause shall not be specified in a data description entry
      *> that:" a) "Has a level-number of 01, 66, 77, or 88". R0 is
      *> of level 01.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF2A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
<<     01  R0 PIC X
               OCCURS 1 TO 3 DEPENDING N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
