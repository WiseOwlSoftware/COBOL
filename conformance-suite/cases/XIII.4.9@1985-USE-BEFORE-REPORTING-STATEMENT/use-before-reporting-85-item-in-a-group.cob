      *>--- conformance-case
      *> id: use-before-reporting-85-item-in-a-group
      *> rules: [1985-SR-XIII.4.9.3-2, 2002-SR-14.8.45.2-9,
      *>    2014-SR-14.9.45.2-9, SR-14.9.49.3-9]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: use-before-reporting-refusal-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.3 SR2: "Identifier-1 must reference a report
      *> group." DL-COL is described in the report section, but it is a
      *> printable item of the report group DL and not a report group.
      *> Fails if every name of the report section
      *> passes for a report group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M6UBIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "M6UBIT.TXT".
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
               10  DL-COL COLUMN NUMBER IS 1
                   PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
<<     U-S SECTION. USE BEFORE REPORTING DL-COL.
       U-P.
           CONTINUE.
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
