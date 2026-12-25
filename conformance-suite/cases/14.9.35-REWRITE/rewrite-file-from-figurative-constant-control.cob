      *>--- conformance-case
      *> id: rewrite-file-from-figurative-constant-control
      *> rules: [2002-SR-14.8.33.2-10, 2014-SR-14.9.33.2-9,
      *>    SR-14.9.35.3-10]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> The control of
      *> rewrite-file-from-figurative-constant:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFIG-C.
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
           REWRITE FILE F FROM "ABCD".
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
