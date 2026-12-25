      *>--- conformance-case
      *> id: use-before-reporting-85-alters-minor-control
      *> rules: [1985-SR-XIII.4.9.3-4, 2002-SR-14.8.45.2-11,
      *>    2014-SR-14.9.45.2-11, SR-14.9.49.3-11]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: use-before-reporting-refusal-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.3 SR4: "A USE BEFORE REPORTING procedure must
      *> not alter the value of any control data item." The report has
      *> two controls, WS-Y the major and WS-X the minor one, and the
      *> MOVE alters the minor one. Fails if only the first control of
      *> the CONTROL clause is protected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M6UBMC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "M6UBMC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X VALUE "X".
       01  WS-Y PIC X VALUE "Y".
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE WS-Y WS-X
           PAGE LIMIT IS 20 LINES.
       01  DL TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-S SECTION. USE BEFORE REPORTING DL.
       U-P.
<<         MOVE "Z" TO WS-X.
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
