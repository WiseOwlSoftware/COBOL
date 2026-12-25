      *>--- conformance-case
      *> id: occurs-dynamic-table-over-a-depending-table
      *> rules: [SR-13.18.38.3-1, 2014-SR-13.18.38.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: occurs-dynamic-table-rules-kept
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR1, for a table of format 4: an entry with
      *> the OCCURS clause shall not be one that b) "Has an
      *> occurs-depending table subordinate to it" (§2002:13.16.36.2
      *> SR1 b: a variable-occurrence data item). E1, subordinate to
      *> T1, is one.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF4B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R1.
<<         05  T1 OCCURS DYNAMIC TO 3. 10  E1 PIC X
                       OCCURS 1 TO 3 DEPENDING N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
