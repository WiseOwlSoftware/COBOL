      *>--- conformance-case
      *> id: occurs-dynamic-table-key-outside-the-table
      *> rules: [SR-13.18.38.3-3, 2014-SR-13.18.38.2-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: occurs-dynamic-table-rules-kept
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR3, for a table of format 4: "The first
      *> specification of data-name-2 shall be the name of either the
      *> entry containing the OCCURS clause or an entry subordinate
      *> to the entry containing the OCCURS clause." S2 stands beside
      *> T2.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF4C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R2.
           05  S2 PIC X.
<<         05  T2 OCCURS DYNAMIC TO 3 ASCENDING S2.
               10  K2 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
