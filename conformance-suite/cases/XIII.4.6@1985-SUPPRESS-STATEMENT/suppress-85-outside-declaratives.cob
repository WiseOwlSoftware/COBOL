      *>--- conformance-case
      *> id: suppress-85-outside-declaratives
      *> rules: [1985-SR-XIII.4.6.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: suppress-85-outside-declaratives-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.6.3 SR1: SUPPRESS may appear only in a USE BEFORE
      *> REPORTING procedure. It stands in a nondeclarative procedure.
      *> The control writes CONTINUE. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSUPM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWSUPM.TXT".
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
<<         SUPPRESS PRINTING.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
