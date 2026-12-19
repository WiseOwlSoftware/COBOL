      *>--- conformance-case
      *> id: SR-13_18_37_3-3
      *> rules: [SR-13.18.37.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.37.3 SR3 (NEXT GROUP clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "NGRELOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC        PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  R1.
       01  DET TYPE IS DETAIL
           LINE NUMBER IS PLUS 1
           NEXT GROUP IS PLUS 2.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DET
           MOVE LINE-COUNTER OF R1 TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E
           GENERATE DET
           MOVE LINE-COUNTER OF R1 TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E
           TERMINATE R1
           CLOSE RPT-FILE
           STOP RUN.
