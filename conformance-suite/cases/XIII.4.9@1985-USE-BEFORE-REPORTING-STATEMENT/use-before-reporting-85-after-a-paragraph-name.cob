      *>--- conformance-case
      *> id: use-before-reporting-85-after-a-paragraph-name
      *> rules: [1985-SR-XIII.4.9.3-1]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the section header, which no USE statement
      *>    follows, and the USE statement, which follows a
      *>    paragraph-name"}
      *> control: use-before-reporting-85-after-a-paragraph-name-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.3 SR1: a USE statement shall immediately follow
      *> a section header of the declaratives and stand in a sentence by
      *> itself; the rest of the section consists of paragraphs. A
      *> paragraph-name stands between the header and the statement. The
      *> control moves the name below it. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UBPARA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "UBPARA.TXT".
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
       DECLARATIVES.
<<     U-S SECTION.
<<     U-P. USE BEFORE REPORTING DL.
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
