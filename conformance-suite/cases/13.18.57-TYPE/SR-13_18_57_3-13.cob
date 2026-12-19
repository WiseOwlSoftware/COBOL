      *>--- conformance-case
      *> id: SR-13_18_57_3-13
      *> rules: [SR-13.18.57.3-13]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.57.3 SR13 (TYPE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEONCE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-PC PIC 9.
       01  WS-PC-E PIC X.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT 20 LINES
           HEADING 1
           FIRST DETAIL 4
           LAST DETAIL 15
           FOOTING 18.
       01  RH-GRP TYPE REPORT HEADING LINE 1.
           05 COLUMN 1 PIC X(5) VALUE "TITLE".
       01  PH-GRP TYPE PAGE HEADING LINE 2.
           05 COLUMN 1 PIC X(4) VALUE "HEAD".
       01  DE-GRP TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(4) VALUE "BODY".
       01  PF-GRP TYPE PAGE FOOTING LINE 19.
           05 COLUMN 1 PIC X(4) VALUE "FOOT".
       01  RF-GRP TYPE REPORT FOOTING LINE PLUS 2.
           05 COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RH-SEC SECTION.
           USE BEFORE REPORTING RH-GRP.
       RH-PAR.
           DISPLAY "RH".
       PH-SEC SECTION.
           USE BEFORE REPORTING PH-GRP.
       PH-PAR.
           DISPLAY "PH".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PAR.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           MOVE WS-PC TO WS-PC-E
           DISPLAY "PC=" WS-PC-E
           GENERATE DE-GRP
           TERMINATE RPT
           CLOSE REPORT-FILE
           DISPLAY "DONE"
           STOP RUN.
