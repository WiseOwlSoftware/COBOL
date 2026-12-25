      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-9-ok
      *> rules: [1985-SR-XV.3.2.3-9]
      *> accept: [85]
      *> requires: [A.4.11, use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-XV_3_2_3-9:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGRPT-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DBGRPT-C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DL TYPE DE LINE PLUS 1.
           05  DET-AMT COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  TYPE CF FINAL LINE PLUS 1.
           05  SC-TOT COLUMN 1 PIC 9(3) SUM WS-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
<<         USE FOR DEBUGGING ON SC-TOT.
       D1-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
