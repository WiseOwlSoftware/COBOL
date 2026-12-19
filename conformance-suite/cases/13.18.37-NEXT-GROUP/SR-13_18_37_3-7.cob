      *>--- conformance-case
      *> id: SR-13_18_37_3-7
      *> rules: [SR-13.18.37.3-7]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.37.3 SR7 (NEXT GROUP clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGPLUS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "NGRPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 10 LINES
           HEADING 1
           FIRST DETAIL 5
           LAST DETAIL 8
           FOOTING 9.
       01  TYPE IS REPORT HEADING
           LINE NUMBER IS 1
           NEXT GROUP IS PLUS 2.
           05 COLUMN 1 PIC X(4) VALUE "HEAD".
       01  DET-LINE TYPE IS DETAIL
           LINE NUMBER IS 5.
           05 COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DET-SEC SECTION.
           USE BEFORE REPORTING DET-LINE.
       DET-PAR.
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE " WS-LC-E.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PAR.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-LINE
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER " WS-LC-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
