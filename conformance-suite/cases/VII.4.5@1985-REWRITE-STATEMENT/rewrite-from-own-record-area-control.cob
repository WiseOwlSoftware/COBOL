      *>--- conformance-case
      *> id: rewrite-from-own-record-area-control
      *> rules: [1985-SR-VII.4.5.3-1]
      *> accept: [85]
      *> requires: [A.3-32]
      *> source-format: fixed
      *>---
      *> The control of
      *> rewrite-from-own-record-area:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSAME-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwsame.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN I-O F.
           READ F AT END MOVE "XXXX" TO R END-READ.
           CLOSE F.
           OPEN I-O F.
           DISPLAY "R".
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
