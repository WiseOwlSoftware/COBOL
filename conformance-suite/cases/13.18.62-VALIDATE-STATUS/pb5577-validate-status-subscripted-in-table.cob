      *>--- conformance-case
      *> id: pb5577-validate-status-subscripted-in-table
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR7 b): "If the VALIDATE-STATUS clause is
      *> specified in an entry that is subject to one or more OCCURS
      *> clauses, identifier-2 shall not be subscripted." (kb/Work
      *> PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSSUBTBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 T PIC 9 OCCURS 3.
       01 MSGS.
          05 M PIC X OCCURS 3 VALIDATE-STATUS "E" WHEN ERROR FOR T (1).
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
