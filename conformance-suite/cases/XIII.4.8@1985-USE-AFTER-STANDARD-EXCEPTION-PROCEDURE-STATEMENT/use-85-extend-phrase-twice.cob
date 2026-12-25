      *>--- conformance-case
      *> id: use-85-extend-phrase-twice
      *> rules: [1985-SR-XIII.4.8.3-6]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the two USE statements, each with EXTEND"}
      *> control: use-85-extend-phrase-twice-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.8.3 SR6: the OUTPUT and EXTEND phrases may each be
      *> specified only once in the declaratives. EXTEND is specified
      *> twice. The control makes the second OUTPUT. Fails if the marked
      *> line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UATWOE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "UATWOE.TXT".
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
       A-S SECTION.
<<         USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       A-P.
           CONTINUE.
       B-S SECTION.
<<         USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       B-P.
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
