      *>--- conformance-case
      *> id: occurs-dynamic-table-key-in-a-group-with-occurs
      *> rules: [SR-13.18.38.3-4, 2014-SR-13.18.38.2-4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: occurs-dynamic-table-rules-kept
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR4, for a table of format 4: when
      *> data-name-2 is subordinate to a group item of the table,
      *> "that group item shall not contain an OCCURS clause". G4 has
      *> one.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF4E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R4.
<<         05  T4 OCCURS DYNAMIC TO 3 ASCENDING K4.
               10  G4 OCCURS 2 TIMES.
                   15  K4 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
