      *>--- conformance-case
      *> id: GR-14_9_46_4-2
      *> rules: [GR-14.9.46.4-2, DOC-A.4.11-24, 2014-GR-14.9.42.3-2]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.46.4 GR2 (TERMINATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.57.4 GR8b) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TERMRPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "TERMRPT.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-E PIC X.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1 FIRST DETAIL 3 FOOTING 18.
       01  RPT-HEAD TYPE IS REPORT HEADING LINE 1.
           05 COLUMN 1 PIC X(4) VALUE "HEAD".
       01  RPT-DET TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "DET".
       01  RPT-FOOT TYPE IS REPORT FOOTING LINE PLUS 1.
           05 COLUMN 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       DECLARATIVES.
       HEAD-SEC SECTION.
           USE BEFORE REPORTING RPT-HEAD.
       HEAD-PARA.
           ADD 1 TO WS-COUNT.
       FOOT-SEC SECTION.
           USE BEFORE REPORTING RPT-FOOT.
       FOOT-PARA.
           ADD 1 TO WS-COUNT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           TERMINATE RPT
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "COUNT " WS-COUNT-E
           INITIATE RPT
           TERMINATE RPT
           DISPLAY "REINITIATED"
           CLOSE RPT-FILE
           STOP RUN.
