      *>--- conformance-case
      *> id: use-before-reporting-85-group-twice
      *> rules: [1985-SR-XIII.4.9.3-2]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the two USE statements, which name one report
      *>    group"}
      *> control: use-before-reporting-85-group-twice-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.3 SR2: identifier-1 shall reference a report
      *> group, and the same identifier-1 shall not appear in two USE
      *> BEFORE REPORTING statements. DL appears in two. The control
      *> names the page heading in the second. Fails if the marked line
      *> is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UBTWICE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "UBTWICE.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X VALUE "X".
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES FIRST DETAIL 3.
       01  PHG TYPE IS PAGE HEADING.
           05  LINE NUMBER IS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "HEAD".
       01  DL TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
<<     U-S SECTION. USE BEFORE REPORTING DL.
       U-P.
           CONTINUE.
<<     V-S SECTION. USE BEFORE REPORTING DL.
       V-P.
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
