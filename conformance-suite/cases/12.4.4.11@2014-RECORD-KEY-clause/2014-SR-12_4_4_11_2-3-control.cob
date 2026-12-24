      *>--- conformance-case
      *> id: 2014-SR-12_4_4_11_2-3-control
      *> rules: [2014-SR-12.4.4.11.2-3, SR-12.4.5.12.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_4_4_11_2-3:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D13AK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "D13AK.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK SOURCE IS K1 K2
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K1 PIC X(3).
           05 K2 PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
