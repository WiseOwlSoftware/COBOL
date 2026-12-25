      *>--- conformance-case
      *> id: use-before-reporting-85-alters-control-item
      *> rules: [1985-SR-XIII.4.9.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: use-before-reporting-85-alters-control-item-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.3 SR4: a USE BEFORE REPORTING procedure shall
      *> not alter the value of any control data item. The MOVE alters
      *> WS-X, the control of the report. The control program moves to
      *> another item. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UBALTER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "UBALTER.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X VALUE "X".
       01  WS-Y PIC X VALUE "Y".
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-X PAGE LIMIT IS 20 LINES.
       01  DL TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-S SECTION. USE BEFORE REPORTING DL.
       U-P.
<<         MOVE "Y" TO WS-X.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
