      *>--- conformance-case
      *> id: 2002-GR-13_7_5_2-p1
      *> rules: [2002-GR-13.7.5.2-p1, 2014-GR-13.8.3-p1,
      *>    2014-GR-13.8.5-p1, 2014-GR-13.8.5.2-p1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.7.5.2 p1 (Report subdivisions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEYS     PIC X(3) VALUE "AAB".
       01  WS-KEY      PIC X.
       01  WS-I        PIC 9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY.
       01  CH-GRP TYPE CONTROL HEADING WS-KEY.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X SOURCE WS-KEY.
       01  DT-GRP TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(2) VALUE "DT".
       01  CF-GRP TYPE CONTROL FOOTING WS-KEY.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(2) VALUE "CF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CH-USE SECTION.
           USE BEFORE REPORTING CH-GRP.
       CH-PARA.
           DISPLAY "CH".
       DT-USE SECTION.
           USE BEFORE REPORTING DT-GRP.
       DT-PARA.
           DISPLAY "DT".
       CF-USE SECTION.
           USE BEFORE REPORTING CF-GRP.
       CF-PARA.
           DISPLAY "CF".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
               MOVE WS-KEYS (WS-I:1) TO WS-KEY
               GENERATE DT-GRP
           END-PERFORM
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
