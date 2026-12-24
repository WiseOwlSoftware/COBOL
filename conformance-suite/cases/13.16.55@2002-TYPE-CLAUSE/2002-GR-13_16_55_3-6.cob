      *>--- conformance-case
      *> id: 2002-GR-13_16_55_3-6
      *> rules: [2002-GR-13.16.55.3-6, 2014-GR-13.18.57.3-6,
      *>    2014-FMT-13.18.57.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.55.3 GR6 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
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
       01  WS-KEY PIC X VALUE "A".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  RH-GRP TYPE RH.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "TITLE".
       01  CH-GRP TYPE CH WS-KEY.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(4) VALUE "HEAD".
       01  DE-GRP TYPE DE.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X SOURCE WS-KEY.
       01  CF-GRP TYPE CF WS-KEY.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(4) VALUE "FOOT".
       01  RF-GRP TYPE RF.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-RH SECTION.
           USE BEFORE REPORTING RH-GRP.
       D-RH-P.
           DISPLAY "RH".
       D-CH SECTION.
           USE BEFORE REPORTING CH-GRP.
       D-CH-P.
           DISPLAY "CH".
       D-DE SECTION.
           USE BEFORE REPORTING DE-GRP.
       D-DE-P.
           DISPLAY "DE".
       D-CF SECTION.
           USE BEFORE REPORTING CF-GRP.
       D-CF-P.
           DISPLAY "CF".
       D-RF SECTION.
           USE BEFORE REPORTING RF-GRP.
       D-RF-P.
           DISPLAY "RF".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DE-GRP
           MOVE "B" TO WS-KEY
           GENERATE DE-GRP
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
