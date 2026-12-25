      *>--- conformance-case
      *> id: pb5577-validate-status-occurrence-counts-control
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>    2002-SR-13.16.60.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of pb5577-validate-status-occurrence-counts and of
      *> validate-status-under-more-occurs-than-its-operand: both items
      *> are subject to one OCCURS clause of 3 occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSCOUNTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  T PIC 9 OCCURS 3.
       01  ST.
           05  M PIC X OCCURS 3
<<            VALIDATE-STATUS "E" WHEN ERROR FOR T.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE REC
           DISPLAY "OK"
           STOP RUN.
