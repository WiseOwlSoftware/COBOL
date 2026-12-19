      *>--- conformance-case
      *> id: GR-13_18_57_4-5
      *> rules: [GR-13.18.57.4-5]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.57.4 GR5 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTYPE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTFILE".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  RH-GRP TYPE IS REPORT HEADING.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "RH".
       01  DE-GRP TYPE IS DETAIL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "DE".
       01  RF-GRP TYPE IS REPORT FOOTING.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "RF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RH-SEC SECTION.
           USE BEFORE REPORTING RH-GRP.
       RH-PARA.
           DISPLAY "RH".
       DE-SEC SECTION.
           USE BEFORE REPORTING DE-GRP.
       DE-PARA.
           DISPLAY "DE".
       RF-SEC SECTION.
           USE BEFORE REPORTING RF-GRP.
       RF-PARA.
           DISPLAY "RF".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           DISPLAY "OPENED"
           INITIATE RPT
           DISPLAY "INITIATED"
           GENERATE DE-GRP
           DISPLAY "GEN1"
           GENERATE DE-GRP
           DISPLAY "GEN2"
           TERMINATE RPT
           DISPLAY "TERMINATED"
           CLOSE RPT-FILE
           STOP RUN.
