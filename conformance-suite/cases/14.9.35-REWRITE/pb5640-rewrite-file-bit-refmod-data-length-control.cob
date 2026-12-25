      *>--- conformance-case
      *> id: pb5640-rewrite-file-bit-refmod-data-length-control
      *> rules: [SR-14.9.35.3-7, 2002-SR-14.8.33.2-7,
      *>    2014-SR-14.9.33.2-6]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb5640-rewrite-file-bit-refmod-data-length:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5640R01-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5640R01.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(1).
       WORKING-STORAGE SECTION.
       01 L PIC 9(2) VALUE 8.
       01 BG.
          05 B8 PIC 1(16) BIT VALUE B"1111111100000000".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE SPACE TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ.
           REWRITE FILE F FROM B8(1:8).
           CLOSE F.
           DISPLAY "OK"
           STOP RUN.
