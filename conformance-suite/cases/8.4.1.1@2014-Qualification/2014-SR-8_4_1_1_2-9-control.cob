      *>--- conformance-case
      *> id: 2014-SR-8_4_1_1_2-9-control
      *> rules: [2014-SR-8.4.1.1.2-9, 2002-SR-8.4.1.1.2-7,
      *>    SR-8.4.2.2.3-9]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_4_1_1_2-9:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCUNQ-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "LCUNQa.txt".
           SELECT P2 ASSIGN TO "LCUNQb.txt".
       DATA DIVISION.
       FILE SECTION.
       FD P1 REPORT IS R1.
       FD P2 REPORT IS R2.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 99 VALUE 0.
       01 WS-NE PIC Z9.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 30 LINES.
       01 D1 TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X VALUE "1".
       RD R2 PAGE LIMIT IS 30 LINES.
       01 D2 TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X VALUE "2".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT P1 P2.
           INITIATE R1 R2.
           GENERATE D1.
           MOVE LINE-COUNTER OF R1 TO WS-N.
           MOVE WS-N TO WS-NE.
           DISPLAY "OK".
           TERMINATE R1 R2.
           CLOSE P1 P2.
           STOP RUN.
