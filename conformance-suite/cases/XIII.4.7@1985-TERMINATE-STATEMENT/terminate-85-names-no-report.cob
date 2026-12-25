      *>--- conformance-case
      *> id: terminate-85-names-no-report
      *> rules: [1985-SR-XIII.4.7.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: terminate-85-names-no-report-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.7.3 SR1: report-name-1 of TERMINATE shall be
      *> defined by a report description entry in the report section.
      *> WS-X is a working-storage item. The control names the report.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTERM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWTERM.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X VALUE "X".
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
<<         TERMINATE WS-X.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
