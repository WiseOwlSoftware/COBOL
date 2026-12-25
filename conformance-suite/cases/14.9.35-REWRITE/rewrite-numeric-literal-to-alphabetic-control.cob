      *>--- conformance-case
      *> id: rewrite-numeric-literal-to-alphabetic-control
      *> rules: [2002-SR-14.8.33.2-6, 2014-SR-14.9.33.2-5,
      *>    SR-14.9.35.3-6]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> The control of
      *> rewrite-numeric-literal-to-alphabetic:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLIT-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwlit.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC A(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE SPACE TO R.
           WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END CONTINUE END-READ.
           REWRITE R FROM "AB".
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
