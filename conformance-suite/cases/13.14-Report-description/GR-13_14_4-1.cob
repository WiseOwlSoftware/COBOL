      *>--- conformance-case
      *> id: GR-13_14_4-1
      *> rules: [GR-13.14.4-1, GR-13.8.4-p1, DOC-A.4.11-4, GR-13.14.1-p1,
      *>    GR-13.4.5.1-p2, GR-13.8.5-p1, SR-13.8.5-p2,
      *>    2014-FMT-8.4.1.1.1, 2014-GR-13.14.3-1, 2014-FMT-13.14.1,
      *>    2014-GR-8.4.5.1.4-p1, FMT-8.4.2.2.2, FMT-13.14.2,
      *>    GR-8.4.6.2.5-p1, 2014-SR-13.8.4-p2, 2014-GR-13.14-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.14.4 GR1 (Report description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.16.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE IS GLOBAL REPORT IS RPT.
       REPORT SECTION.
       RD  RPT GLOBAL PAGE LIMIT IS 20 LINES.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS 5.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           CALL "INNERP"
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-PC PIC 99.
       01  WS-PC-E PIC Z9.
       01  WS-LC-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE " WS-PC-E " " WS-LC-E
           GENERATE DET-LINE
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER " WS-PC-E " " WS-LC-E
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
