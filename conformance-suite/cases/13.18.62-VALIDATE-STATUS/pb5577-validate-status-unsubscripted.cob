      *>--- conformance-case
      *> id: pb5577-validate-status-unsubscripted
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR7 a): the entry is subject to no OCCURS
      *> clause, so "identifier-2 shall be subscripted. The number of
      *> subscripts shall be the same as the number of nested OCCURS
      *> clauses to which the data item referenced by identifier-2 is
      *> subject." (kb/Work PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSNOSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 T PIC 9 OCCURS 3.
       01 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR T.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
