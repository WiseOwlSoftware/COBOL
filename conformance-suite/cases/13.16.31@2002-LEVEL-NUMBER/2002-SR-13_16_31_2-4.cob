      *>--- conformance-case
      *> id: 2002-SR-13_16_31_2-4
      *> rules: [2002-SR-13.16.31.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.31.2 SR4 (Level-number). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLEVEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RDLEVEL.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X(5).
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL.
           02 LINE NUMBER IS PLUS 1.
              49 COLUMN 1 PIC X(5) SOURCE WS-X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DL-USE SECTION.
           USE BEFORE REPORTING DL.
       DL-PARA.
           DISPLAY "REPORTING " WS-X.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "ALPHA" TO WS-X
           GENERATE DL
           MOVE "DELTA" TO WS-X
           GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
