      *>--- conformance-case
      *> id: pb5577-validate-status-occurrence-counts
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR7 b): "the number of occurrences specified
      *> in the corresponding OCCURS clauses shall be equal." T occurs 3
      *> times and M 4. (kb/Work PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSCOUNTS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 T PIC 9 OCCURS 3.
       01 MSGS.
          05 M PIC X OCCURS 4 VALIDATE-STATUS "E" WHEN ERROR FOR T.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
