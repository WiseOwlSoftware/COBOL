      *>--- conformance-case
      *> id: pb1212-external-file-record-strong-type-control
      *> rules: [SR-13.18.22.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of pb1212-external-file-record-strong-type: the
      *> type declaration is external too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTFRECC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "extfrecc.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL.
       01  R TYPE ST.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG EXTERNAL.
           05  A PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
