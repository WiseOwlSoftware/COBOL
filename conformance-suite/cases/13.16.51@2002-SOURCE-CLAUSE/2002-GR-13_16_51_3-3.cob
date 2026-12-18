      *>--- conformance-case
      *> id: 2002-GR-13_16_51_3-3
      *> rules: [2002-GR-13.16.51.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.51.3 GR3 (SOURCE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCSUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT    PIC 9(3) VALUE 0.
       01  WS-AMT2   PIC 9(3) VALUE 0.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE WS-AMT.
           05 DL-HIDDEN PIC 9(3) SOURCE WS-AMT2.
       01  FT-GRP TYPE IS CONTROL FOOTING FINAL LINE PLUS 2.
           05 FT-TOTAL COLUMN 1 PIC 9(5) SUM DL-HIDDEN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FT-SEC SECTION.
           USE BEFORE REPORTING FT-GRP.
       FT-PARA.
           DISPLAY FT-TOTAL.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE 1 TO WS-AMT.
           MOVE 10 TO WS-AMT2.
           GENERATE DL.
           MOVE 2 TO WS-AMT.
           MOVE 20 TO WS-AMT2.
           GENERATE DL.
           MOVE 3 TO WS-AMT.
           MOVE 30 TO WS-AMT2.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
