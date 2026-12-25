      *>--- conformance-case
      *> id: pb743-record-key-mixed-categories-control
      *> rules: [2002-SR-12.3.4.12.2-2, 2014-SR-12.4.4.11.2-2,
      *>    SR-12.4.5.12.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> The control of pb743-record-key-mixed-categories:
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
