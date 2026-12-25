      *>--- conformance-case
      *> id: use-85-extend-phrase-twice-ok
      *> rules: [1985-SR-XIII.4.8.3-6]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of use-85-extend-phrase-twice:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UATWOE-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "UATWOE-C.TXT".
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
