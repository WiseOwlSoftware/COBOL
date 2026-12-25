      *>--- conformance-case
      *> id: 2014-SR-12_4_4_5_2-5-control
      *> rules: [2014-SR-12.4.4.5.2-5, SR-12.4.5.6.3-5,
      *>    2002-SR-12.3.4.5.2-5]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_4_4_5_2-5:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A5DK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a5dK.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS AK SOURCE IS B C
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 9 TO 12 CHARACTERS.
       01 R.
          05 K PIC X(3).
          05 B PIC X(3).
          05 C PIC X(3).
          05 D PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
