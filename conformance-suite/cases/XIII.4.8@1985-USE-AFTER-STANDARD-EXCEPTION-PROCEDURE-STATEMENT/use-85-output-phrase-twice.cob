      *>--- conformance-case
      *> id: use-85-output-phrase-twice
      *> rules: [1985-SR-XIII.4.8.3-6]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the two USE statements, each with OUTPUT"}
      *> control: use-85-output-phrase-twice-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.8.3 SR6: the OUTPUT and EXTEND phrases may each be
      *> specified only once in the declaratives. OUTPUT is specified
      *> twice. The control makes the second EXTEND. Fails if the marked
      *> line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UATWOO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "UATWOO.TXT".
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
<<         USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       A-P.
           CONTINUE.
       B-S SECTION.
<<         USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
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
