      *>--- conformance-case
      *> id: pb5579-rewrite-file-bit-misaligned-control
      *> rules: [SR-14.9.35.3-7, 2002-SR-14.8.33.2-7,
      *>    2014-SR-14.9.33.2-6]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb5579-rewrite-file-bit-misaligned:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N10-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N10.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       01 BT.
          05 B1 PIC 1(3) BIT.
          05 B2 PIC 1(8) BIT.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE SPACE TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ.
           REWRITE FILE F FROM W10.
           CLOSE F.
           DISPLAY "OK"
           STOP RUN.
