      *>--- conformance-case
      *> id: use-before-reporting-85-not-a-sentence-by-itself
      *> rules: [1985-SR-XIII.4.9.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: use-before-reporting-85-not-a-sentence-by-itself-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.3 SR1: a USE statement shall immediately follow
      *> a section header of the declaratives and stand in a sentence by
      *> itself; the rest of the section consists of paragraphs. A
      *> DISPLAY stands in the sentence of the statement. The control
      *> ends the sentence after the statement. Fails if the marked line
      *> is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UBSENT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "UBSENT.TXT".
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
<<     U-S SECTION. USE BEFORE REPORTING DL DISPLAY "U".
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
