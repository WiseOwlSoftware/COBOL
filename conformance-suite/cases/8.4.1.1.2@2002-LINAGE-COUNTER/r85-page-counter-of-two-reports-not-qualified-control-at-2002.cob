      *>--- conformance-case
      *> id: r85-page-counter-of-two-reports-not-qualified-control-at-2002
      *> rules: [2002-SR-8.4.1.1.2-8, 2014-SR-8.4.1.1.2-10,
      *>    SR-8.4.2.2.3-10]
      *> requires: [A.4.11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of r85-page-counter-of-two-reports-not-qualified:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C58-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "own85c58.txt".
           SELECT P2 ASSIGN TO "own85d58.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1
           REPORT IS R1.
       FD  P2
           REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 0.
       REPORT SECTION.
       RD  R1
           PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE N.
       RD  R2
           PAGE LIMIT IS 30 LINES.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE N.
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT P1 P2.
           INITIATE R1 R2.
           MOVE PAGE-COUNTER OF R1 TO N.
           TERMINATE R1 R2.
           CLOSE P1 P2.
           DISPLAY "OK".
           STOP RUN.
