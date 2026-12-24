      *>--- conformance-case
      *> id: 2002-SR-14_8_20_2-2
      *> rules: [2002-SR-14.8.20.2-2, 2014-SR-14.9.20.2-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.8.20.2 SR2 (INITIATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 13.12.3 GR1: a report-name is global only if its RD has the
      *> GLOBAL clause; a GLOBAL FD does not make RPT global, so INNERP
      *> cannot reference RPT (SR1); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD RFILE IS GLOBAL
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 WS-PC PIC Z9.
       01 WS-LC PIC Z9.
       REPORT SECTION.
       RD RPT IS GLOBAL.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RFILE
           CALL "INNERP"
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           MOVE LINE-COUNTER OF RPT TO WS-LC
           DISPLAY "PAGE " WS-PC
           DISPLAY "LINE " WS-LC
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           INITIATE RPT
           DISPLAY "INITIATED"
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
