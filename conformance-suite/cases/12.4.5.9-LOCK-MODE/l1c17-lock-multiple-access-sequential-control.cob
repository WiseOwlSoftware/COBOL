      *>--- conformance-case
      *> id: l1c17-lock-multiple-access-sequential-control
      *> rules: [SR-12.4.5.9.3-2, 2014-SR-12.4.4.8.2-1,
      *>    2002-SR-12.3.4.8.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> The control of l1c17-lock-multiple-access-sequential:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17DK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "L1C17DK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS R-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY  PIC X(4).
          05 R-DATA PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
