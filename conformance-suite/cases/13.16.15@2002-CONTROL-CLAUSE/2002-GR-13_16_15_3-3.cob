      *>--- conformance-case
      *> id: 2002-GR-13_16_15_3-3
      *> rules: [2002-GR-13.16.15.3-3, 2014-GR-13.18.16.3-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.15.3 GR3 (CONTROL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLBRK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X VALUE "A".
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY
           PAGE LIMIT IS 60 LINES.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X SOURCE WS-KEY.
       01  CF-KEY TYPE IS CONTROL FOOTING WS-KEY LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-SECT SECTION.
           USE BEFORE REPORTING CF-KEY.
       CF-PARA.
           DISPLAY "CONTROL BREAK".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "A" TO WS-KEY
           DISPLAY "GEN 1"
           GENERATE DET-LINE
           DISPLAY "GEN 2"
           GENERATE DET-LINE
           MOVE "B" TO WS-KEY
           DISPLAY "GEN 3"
           GENERATE DET-LINE
           DISPLAY "TERMINATE"
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
