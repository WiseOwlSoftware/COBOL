      *>--- conformance-case
      *> id: terminate-85-second-name-no-report
      *> rules: [1985-SR-XIII.4.7.3-1, 2002-SR-14.8.42.2-1,
      *>    2014-SR-14.9.42.2-1, SR-14.9.46.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: use-before-reporting-refusal-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.7.3 SR1: "Report-name-1 must be defined by a
      *> report description entry in the Report Section of the Data
      *> Division." The first operand of the TERMINATE is the report,
      *> the second, WS-X, is a working-storage item. The control has a
      *> legal statement with two report-names. Fails if only the first
      *> operand is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M6TRM2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "M6TRM2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X VALUE "X".
       01  WS-Y PIC X VALUE "Y".
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES.
       01  DL TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
<<         TERMINATE RPT WS-X.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
