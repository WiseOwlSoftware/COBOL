      *>--- conformance-case
      *> id: occurs-depending-table-key-in-a-group-with-occurs
      *> rules: [SR-13.18.38.3-4, 2014-SR-13.18.38.2-4,
      *>    2002-SR-13.16.36.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: occurs-depending-table-rules-kept
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR4, for a table of format 2: when
      *> data-name-2 is subordinate to a group item of the table,
      *> "that group item shall not contain an OCCURS clause". G4 has
      *> one.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF2E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R4.
<<         05  T4 OCCURS 1 TO 3 DEPENDING N ASCENDING K4.
               10  G4 OCCURS 2 TIMES.
                   15  K4 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
