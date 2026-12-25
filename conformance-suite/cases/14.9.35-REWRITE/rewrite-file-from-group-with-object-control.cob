      *>--- conformance-case
      *> id: rewrite-file-from-group-with-object-control
      *> rules: [2002-SR-14.8.33.2-12, 2014-SR-14.9.33.2-11,
      *>    SR-14.9.35.3-12]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> The control of
      *> rewrite-file-from-group-with-object:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWOBG-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwobg.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF STRONG.
          05 A1 PIC X(4).
          05 A2 USAGE OBJECT REFERENCE.
       01 G TYPE T1.
       01 T2 IS TYPEDEF STRONG.
          05 A3 PIC X(4).
       01 H TYPE T2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE SPACE TO R.
           WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END CONTINUE END-READ.
           REWRITE FILE F FROM H.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
