      *>--- conformance-case
      *> id: 2014-SR-12_4_4_5_2-1-2-control
      *> rules: [2014-SR-12.4.4.5.2-1, 2014-SR-12.4.4.11.2-1]
      *> accept: [2014]
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_4_4_5_2-1-2:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1D2K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a1d2K.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS AK SOURCE IS K AX
                   WITH DUPLICATES
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 T OCCURS 2.
             10 A PIC X(2).
       05 AX PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
