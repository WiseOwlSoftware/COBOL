      *>--- conformance-case
      *> id: rewrite-numeric-literal-to-alphabetic
      *> rules: [2002-SR-14.8.33.2-6, 2014-SR-14.9.33.2-5,
      *>    SR-14.9.35.3-6]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: rewrite-numeric-literal-to-alphabetic-control
      *>---
      *> The leg of §2002:14.8.33.2 SR6, §2014:14.9.33.2 SR5,
      *> §2023:14.9.35.3 SR6: literal-1: a numeric literal is no valid
      *> sender to an alphabetic record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLIT.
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
<<         REWRITE R FROM 5.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
