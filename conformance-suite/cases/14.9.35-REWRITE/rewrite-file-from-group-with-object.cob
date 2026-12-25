      *>--- conformance-case
      *> id: rewrite-file-from-group-with-object
      *> rules: [2002-SR-14.8.33.2-12, 2014-SR-14.9.33.2-11,
      *>    SR-14.9.35.3-12]
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: rewrite-file-from-group-with-object-control
      *>---
      *> The leg of §2002:14.8.33.2 SR12, §2014:14.9.33.2 SR11,
      *> §2023:14.9.35.3 SR12: a strongly-typed group, a valid sender
      *> for the implicit MOVE, whose subordinate item is an object
      *> reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWOBG.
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
<<         REWRITE FILE F FROM G.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
