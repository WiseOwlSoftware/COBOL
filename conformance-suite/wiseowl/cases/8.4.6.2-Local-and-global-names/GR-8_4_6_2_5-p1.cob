      *>--- conformance-case
      *> id: GR-8_4_6_2_5-p1
      *> rules: [GR-8.4.6.2.5-p1]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.5: LINE-COUNTER of a report without GLOBAL is local.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R5O.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "r.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F  REPORT IS RP.
       REPORT SECTION.
       RD RP  PAGE LIMIT 20.
       01 DL TYPE DETAIL.
          05 LINE PLUS 1.
            10 COLUMN 1 PIC X VALUE "d".
       PROCEDURE DIVISION.
       M.
           CONTINUE.
           CALL "R5M".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R5M.
       PROCEDURE DIVISION.
       M.
           CONTINUE.
           CALL "R5D".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R5D.

       PROCEDURE DIVISION.
       M.
           DISPLAY LINE-COUNTER.
           EXIT PROGRAM.
       END PROGRAM R5D.
       END PROGRAM R5M.
       END PROGRAM R5O.
