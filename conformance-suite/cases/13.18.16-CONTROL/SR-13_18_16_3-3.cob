      *>--- conformance-case
      *> id: SR-13_18_16_3-3
      *> rules: [SR-13.18.16.3-3, 2014-FMT-13.18.16.1,
      *>    2014-SR-13.18.16.2-3]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The rule is §2014:13.18.16.2 SR3 at 2014.
      *> §2023:13.18.16.3 SR3 (CONTROL clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.46.4 GR3b) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLRULE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05 WS-KEY   PIC X.
           05 WS-TAB   PIC X OCCURS 3 TIMES.
       01  WS-AMT      PIC 99.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X SOURCE WS-KEY.
           05 COLUMN 3 PIC 99 SOURCE WS-AMT.
       01  CF-GRP TYPE IS CONTROL FOOTING WS-KEY LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-SECT SECTION.
           USE BEFORE REPORTING CF-GRP.
       CF-PARA.
           DISPLAY "CF".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "A" TO WS-KEY
           MOVE 10 TO WS-AMT
           GENERATE DET
           MOVE "B" TO WS-KEY
           MOVE 5 TO WS-AMT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "END"
           STOP RUN.
