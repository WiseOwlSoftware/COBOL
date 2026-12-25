      *>--- conformance-case
      *> id: occurs-depending-table-over-a-depending-table
      *> rules: [SR-13.18.38.3-1, 2014-SR-13.18.38.2-1,
      *>    2002-SR-13.16.36.2-1, 1985-SR-VI.5.8.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-depending-table-rules-kept
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR1, for a table of format 2: an entry with
      *> the OCCURS clause shall not be one that b) "Has an
      *> occurs-depending table subordinate to it" (§2002:13.16.36.2
      *> SR1 b: a variable-occurrence data item). E1, subordinate to
      *> T1, is one.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF2B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R1.
<<         05  T1 OCCURS 1 TO 3 DEPENDING N. 10  E1 PIC X
                       OCCURS 1 TO 3 DEPENDING N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
