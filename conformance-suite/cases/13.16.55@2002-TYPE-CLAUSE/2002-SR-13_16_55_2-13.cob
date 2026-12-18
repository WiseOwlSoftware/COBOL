      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-13
      *> rules: [2002-SR-13.16.55.2-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR13 (TYPE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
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
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 15
           FOOTING 18.
       01  RH-GRP TYPE IS REPORT HEADING LINE NUMBER IS 1.
           05  COLUMN 1 PIC X(6) VALUE "REPORT".
       01  PH-GRP TYPE IS PAGE HEADING LINE NUMBER IS 2.
           05  COLUMN 1 PIC X(4) VALUE "PAGE".
       01  DE-GRP TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(6) VALUE "DETAIL".
       01  PF-GRP TYPE IS PAGE FOOTING LINE NUMBER IS 19.
           05  COLUMN 1 PIC X(7) VALUE "PAGEEND".
       01  RF-GRP TYPE IS REPORT FOOTING LINE NUMBER IS 20.
           05  COLUMN 1 PIC X(9) VALUE "REPORTEND".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RH-SEC SECTION.
           USE BEFORE REPORTING RH-GRP.
       RH-PARA.
           DISPLAY "RH".
       PH-SEC SECTION.
           USE BEFORE REPORTING PH-GRP.
       PH-PARA.
           DISPLAY "PH".
       DE-SEC SECTION.
           USE BEFORE REPORTING DE-GRP.
       DE-PARA.
           DISPLAY "DE".
       PF-SEC SECTION.
           USE BEFORE REPORTING PF-GRP.
       PF-PARA.
           DISPLAY "PF".
       RF-SEC SECTION.
           USE BEFORE REPORTING RF-GRP.
       RF-PARA.
           DISPLAY "RF".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           GENERATE DE-GRP
           TERMINATE RPT
           CLOSE REPORT-FILE
           DISPLAY "DONE"
           STOP RUN.
