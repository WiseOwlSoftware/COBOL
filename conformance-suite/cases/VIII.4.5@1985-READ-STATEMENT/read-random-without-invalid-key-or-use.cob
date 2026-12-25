      *>--- conformance-case
      *> id: read-random-without-invalid-key-or-use
      *> rules: [1985-SR-VIII.4.5.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: read-random-without-invalid-key-or-use-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDNOIK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdnoik.dat"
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
           OPEN INPUT F.
           MOVE 1 TO RK.
<<         READ F.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
