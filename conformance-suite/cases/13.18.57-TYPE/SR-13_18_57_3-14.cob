      *>--- conformance-case
      *> id: SR-13_18_57_3-14
      *> rules: [SR-13.18.57.3-14]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.57.3 SR14 (TYPE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLHDFT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-DATA         PIC X(3) VALUE "AAB".
       01  WS-TAB REDEFINES WS-DATA.
           05 WS-ENT       PIC X OCCURS 3 TIMES.
       01  WS-KEY          PIC X.
       01  WS-I            PIC 9.
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE FINAL WS-KEY.
       01  CH-FINAL TYPE IS CONTROL HEADING FINAL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "START".
       01  DET TYPE IS DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X SOURCE WS-KEY.
       01  CF-KEY TYPE IS CONTROL FOOTING WS-KEY.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(3) VALUE "END".
       01  CF-FINAL TYPE IS CONTROL FOOTING FINAL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "TOTAL".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CHF SECTION.
           USE BEFORE REPORTING CH-FINAL.
       D-CHF-P.
           DISPLAY "CH FINAL".
       D-DET SECTION.
           USE BEFORE REPORTING DET.
       D-DET-P.
           DISPLAY "DET".
       D-CFK SECTION.
           USE BEFORE REPORTING CF-KEY.
       D-CFK-P.
           DISPLAY "CF KEY".
       D-CFF SECTION.
           USE BEFORE REPORTING CF-FINAL.
       D-CFF-P.
           DISPLAY "CF FINAL".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
              MOVE WS-ENT (WS-I) TO WS-KEY
              GENERATE DET
           END-PERFORM
           TERMINATE RPT
           CLOSE REPORT-FILE
           STOP RUN.
