      *>--- conformance-case
      *> id: rewrite-invalid-key-missing-relative-dynamic-control
      *> rules: [1985-SR-VIII.4.6.3-4]
      *> accept: [85]
      *> source-format: fixed
      *> requires: [A.3-32, A.3-35]
      *>---
      *> The control of
      *> rewrite-invalid-key-missing-relative-dynamic:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWNOID-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwnoid.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 K PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN I-O F.
           MOVE 1 TO K.
           MOVE "ABCD" TO R.
           REWRITE R INVALID KEY DISPLAY "NONE" END-REWRITE.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
