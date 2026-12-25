      *>--- conformance-case
      *> id: rewrite-with-lock-automatic-control
      *> rules: [2002-SR-14.8.33.2-5, 2014-SR-14.9.33.2-4,
      *>    SR-14.9.35.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.7]
      *> source-format: fixed
      *>---
      *> The control of
      *> rewrite-with-lock-automatic:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLKA-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwlka.dat"
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE SPACE TO R.
           WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END CONTINUE END-READ.
           REWRITE R.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
