      *>--- conformance-case
      *> id: SR-13_18_57_3-12
      *> rules: [SR-13.18.57.3-12, 2014-SR-13.18.57.2-12]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR12 (TYPE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.57.3 SR12) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWPAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWPAGE.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-PH PIC 9 VALUE 0.
       01  WS-PF PIC 9 VALUE 0.
       01  WS-PH-E PIC X.
       01  WS-PF-E PIC X.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING IS 1
           FIRST DETAIL IS 3
           LAST DETAIL IS 15
           FOOTING IS 17.
       01  PH-GRP TYPE IS PAGE HEADING LINE NUMBER IS 1.
           05  COLUMN 1 PIC X(6) VALUE "HEADER".
       01  DT-GRP TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(6) VALUE "DETAIL".
       01  PF-GRP TYPE IS PAGE FOOTING LINE NUMBER IS 19.
           05  COLUMN 1 PIC X(6) VALUE "FOOTER".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-SEC SECTION.
           USE BEFORE REPORTING PH-GRP.
       PH-PARA.
           ADD 1 TO WS-PH.
       PF-SEC SECTION.
           USE BEFORE REPORTING PF-GRP.
       PF-PARA.
           ADD 1 TO WS-PF.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DT-GRP
           MOVE WS-PH TO WS-PH-E
           MOVE WS-PF TO WS-PF-E
           DISPLAY "PH " WS-PH-E " PF " WS-PF-E
           TERMINATE RPT
           MOVE WS-PH TO WS-PH-E
           MOVE WS-PF TO WS-PF-E
           DISPLAY "PH " WS-PH-E " PF " WS-PF-E
           CLOSE RPT-FILE
           STOP RUN.
