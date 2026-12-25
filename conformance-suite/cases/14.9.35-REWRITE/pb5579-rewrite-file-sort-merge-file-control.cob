      *>--- conformance-case
      *> id: pb5579-rewrite-file-sort-merge-file-control
      *> rules: [SR-14.9.35.3-11, 2002-SR-14.8.33.2-11, SR-13.4.6.3-3,
      *>    SR-9.1.19-p2, 2014-SR-13.4.5.2-3, 2014-SR-14.9.33.2-10]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb5579-rewrite-file-sort-merge-file:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N14-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N14.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT S ASSIGN TO "P5579N14s.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       SD S.
       01 RS PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE SPACE TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           REWRITE FILE F FROM W10
           CLOSE F.
           DISPLAY "OK"
           STOP RUN.
