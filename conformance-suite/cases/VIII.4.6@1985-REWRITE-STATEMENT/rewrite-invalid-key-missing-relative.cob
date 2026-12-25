      *>--- conformance-case
      *> id: rewrite-invalid-key-missing-relative
      *> rules: [1985-SR-VIII.4.6.3-4]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: rewrite-invalid-key-missing-relative-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWNOIK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwnoik.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN I-O F.
           MOVE 1 TO RK.
           MOVE "ABCD" TO R.
<<         REWRITE R.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
