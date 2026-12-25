      *>--- conformance-case
      *> id: rewrite-from-own-record-area
      *> rules: [1985-SR-VII.4.5.3-1]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: rewrite-from-own-record-area-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSAME.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwsame.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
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
<<         REWRITE R FROM R.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
