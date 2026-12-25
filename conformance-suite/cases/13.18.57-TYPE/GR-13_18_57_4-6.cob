      *>--- conformance-case
      *> id: GR-13_18_57_4-6
      *> rules: [GR-13.18.57.4-6, DOC-A.4.11-18, 2014-GR-13.18.57.3-6,
      *>    2014-DOC-A.4.10-18]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR6 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTYPE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWTYPE.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC X.
       01  WS-IDX  PIC 9.
       01  WS-KEYS PIC X(3) VALUE "AAB".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  RH-GRP TYPE REPORT HEADING.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(2) VALUE "RH".
       01  CH-GRP TYPE CONTROL HEADING WS-KEY.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(2) VALUE "CH".
       01  DE-GRP TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(2) VALUE "DE".
       01  CF-GRP TYPE CONTROL FOOTING WS-KEY.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(2) VALUE "CF".
       01  RF-GRP TYPE REPORT FOOTING.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(2) VALUE "RF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-RH SECTION.
           USE BEFORE REPORTING RH-GRP.
       D-RH-P.
           DISPLAY "RH".
       D-CH SECTION.
           USE BEFORE REPORTING CH-GRP.
       D-CH-P.
           DISPLAY "CH " WS-KEY.
       D-DE SECTION.
           USE BEFORE REPORTING DE-GRP.
       D-DE-P.
           DISPLAY "DE " WS-KEY.
       D-CF SECTION.
           USE BEFORE REPORTING CF-GRP.
       D-CF-P.
           DISPLAY "CF".
       D-RF SECTION.
           USE BEFORE REPORTING RF-GRP.
       D-RF-P.
           DISPLAY "RF".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           PERFORM VARYING WS-IDX FROM 1 BY 1 UNTIL WS-IDX > 3
              MOVE WS-KEYS(WS-IDX:1) TO WS-KEY
              GENERATE DE-GRP
           END-PERFORM
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
