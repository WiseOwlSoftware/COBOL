      *>--- conformance-case
      *> id: rewrite-file-from-figurative-constant
      *> rules: [2002-SR-14.8.33.2-10, 2014-SR-14.9.33.2-9,
      *>    SR-14.9.35.3-10]
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: rewrite-file-from-figurative-constant-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFIG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RWFIG.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  IDX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE SPACE TO R.
           WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END CONTINUE END-READ.
<<         REWRITE FILE F FROM SPACE.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
