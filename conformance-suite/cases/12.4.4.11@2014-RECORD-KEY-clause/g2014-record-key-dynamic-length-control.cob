      *>--- conformance-case
      *> id: g2014-record-key-dynamic-length-control
      *> rules: [2014-SR-12.4.4.11.2-3, SR-12.4.5.12.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-40, A.4.5]
      *> source-format: fixed
      *>---
      *> The control of g2014-record-key-dynamic-length:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D13ABK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "D13ABK.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K1
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K1 PIC X(3).
           05 K2 PIC X DYNAMIC LENGTH.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
