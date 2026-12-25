      *>--- conformance-case
      *> id: occurs-depending-table-key-outside-the-table
      *> rules: [SR-13.18.38.3-3, 2014-SR-13.18.38.2-3,
      *>    2002-SR-13.16.36.2-3, 1985-SR-VI.5.8.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-depending-table-rules-kept
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR3, for a table of format 2: "The first
      *> specification of data-name-2 shall be the name of either the
      *> entry containing the OCCURS clause or an entry subordinate
      *> to the entry containing the OCCURS clause." S2 stands beside
      *> T2.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R2.
           05  S2 PIC X.
<<         05  T2 OCCURS 1 TO 3 DEPENDING N ASCENDING S2.
               10  K2 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
