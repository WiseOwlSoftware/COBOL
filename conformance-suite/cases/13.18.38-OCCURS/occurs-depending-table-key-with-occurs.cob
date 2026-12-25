      *>--- conformance-case
      *> id: occurs-depending-table-key-with-occurs
      *> rules: [SR-13.18.38.3-6, 2014-SR-13.18.38.2-6,
      *>    2002-SR-13.16.36.2-6, 1985-SR-VI.5.8.3-11]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-depending-table-rules-kept
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR6, for a table of format 2: "The data
      *> item identified by data-name-2 shall not contain an OCCURS
      *> clause except when data-name-2 is the subject of the entry."
      *> K6 has one.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF2G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R6.
<<         05  T6 OCCURS 1 TO 3 DEPENDING N ASCENDING K6.
               10  K6 PIC X OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
