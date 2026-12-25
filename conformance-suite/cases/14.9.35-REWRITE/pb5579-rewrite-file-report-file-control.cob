      *>--- conformance-case
      *> id: pb5579-rewrite-file-report-file-control
      *> rules: [SR-14.9.35.3-11, 2002-SR-14.8.33.2-11,
      *>    2014-SR-14.9.33.2-10]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.11, A.4.13]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb5579-rewrite-file-report-file:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579R02-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579R02.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT RPF ASSIGN TO "r.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       FD RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       REPORT SECTION.
       RD RPT.
       01 LN TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE SPACE TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           REWRITE FILE F FROM W10
           CLOSE F.
           DISPLAY "OK"
           STOP RUN.
