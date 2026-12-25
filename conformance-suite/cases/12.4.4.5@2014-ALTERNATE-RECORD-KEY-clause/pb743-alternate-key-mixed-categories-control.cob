      *>--- conformance-case
      *> id: pb743-alternate-key-mixed-categories-control
      *> rules: [2002-SR-12.3.4.5.2-2, 2014-SR-12.4.4.5.2-2,
      *>    SR-12.4.5.6.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> The control of pb743-alternate-key-mixed-categories:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3DK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a3dK.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS AK SOURCE IS B D
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 B PIC X(3).
          05 D PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
