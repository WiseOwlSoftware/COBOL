      *>--- conformance-case
      *> id: SR-13_18_37_3-4
      *> rules: [SR-13.18.37.3-4]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.37.3 SR4 (NEXT GROUP clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 9(3).
       01  WS-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL
           LINE NUMBER IS PLUS 1
           NEXT GROUP IS PLUS 2.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DTL
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E
           GENERATE DTL
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
