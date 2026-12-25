      *>--- conformance-case
      *> id: 2014-SR-12_4_4_11_2-1-2-control
      *> rules: [2014-SR-12.4.4.11.2-1]
      *> accept: [2014]
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_4_4_11_2-1-2:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D11ABK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "D11ABK.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK SOURCE IS D
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 T OCCURS 2.
              10 K PIC X(3).
           05 D PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
