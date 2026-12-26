      *>--- conformance-case
      *> id: sum-in-a-second-report-of-its-own-addend-85
      *> rules: [1985-SR-XIII.3.19.3-1, 1985-GR-XIII.3.19.4-9]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb5253_sum_counter_of_another_report_refused_at_85: BTOT, in
      *> the second report, sums the item WS-AMT and not a sum counter
      *> of the first report. Its detail is generated once with -5.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5253C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFIL ASSIGN TO "PB5253CR.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFIL REPORTS ARE RPT RPT2.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC S9(3)V9 VALUE -5.5.
       01  WS-E PIC -999.9.
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE FINAL.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC -999.9 SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05 ATOT COLUMN 1 PIC -ZZ9.9 SUM WS-AMT.
       RD  RPT2
           CONTROLS ARE FINAL.
       01  DET2 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC -999.9 SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05 BTOT COLUMN 1 PIC -ZZ9.9 SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFIL.
           INITIATE RPT RPT2.
           GENERATE DET.
           GENERATE DET2.
           MOVE BTOT TO WS-E.
           DISPLAY "SUM OF THE SECOND REPORT " WS-E.
           TERMINATE RPT2.
           TERMINATE RPT.
           CLOSE RFIL.
           STOP RUN.
