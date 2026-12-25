      *>--- conformance-case
      *> id: type-first-record-of-a-file-weak
      *> rules: [2002-SR-13.16.55.2-4, 2014-SR-13.18.57.2-4,
      *>    SR-13.18.57.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> type-strong-first-record-of-a-file-redefined:
      *> the type is weak.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYSTRFSC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "TYSTRFSC.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-TYPED TYPE ST.
       01  F-OTHER PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF.
           05  ST-A PIC X(2).
           05  ST-B PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
