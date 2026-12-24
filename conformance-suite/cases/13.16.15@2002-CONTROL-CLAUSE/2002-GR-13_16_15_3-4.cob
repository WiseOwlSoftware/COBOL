      *>--- conformance-case
      *> id: 2002-GR-13_16_15_3-4
      *> rules: [2002-GR-13.16.15.3-4, 2014-GR-13.18.16.3-4]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.15.3 GR4 (CONTROL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLBRK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "CTLBRK.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY.
       01  DET TYPE IS DETAIL.
           02  LINE NUMBER IS PLUS 1.
               03  COLUMN NUMBER IS 1 PIC X SOURCE WS-KEY.
       01  CF-KEY TYPE IS CONTROL FOOTING WS-KEY.
           02  LINE NUMBER IS PLUS 1.
               03  COLUMN NUMBER IS 1 PIC X SOURCE WS-KEY.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-SECT SECTION.
           USE BEFORE REPORTING CF-KEY.
       CF-PARA.
           DISPLAY "CF " WS-KEY.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "A" TO WS-KEY
           GENERATE DET
           MOVE "B" TO WS-KEY
           GENERATE DET
           DISPLAY "AFTER " WS-KEY
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
