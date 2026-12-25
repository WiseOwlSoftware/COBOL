      *>--- conformance-case
      *> id: occurs-dynamic-table-key-with-occurs
      *> rules: [SR-13.18.38.3-6, 2014-SR-13.18.38.2-6]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: occurs-dynamic-table-rules-kept
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR6, for a table of format 4: "The data
      *> item identified by data-name-2 shall not contain an OCCURS
      *> clause except when data-name-2 is the subject of the entry."
      *> K6 has one.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF4G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R6.
<<         05  T6 OCCURS DYNAMIC TO 3 ASCENDING K6.
               10  K6 PIC X OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
