      *>--- conformance-case
      *> id: 2002-SR-8_4_2_1_2-12
      *> rules: [2002-SR-8.4.2.1.2-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.1.2 SR12 (Identifier). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-PC PIC 9.
       01  WS-LC PIC 9.
       01  WS-PC-E PIC X.
       01  WS-LC-E PIC X.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 60 LINES.
       01  RPT-DTL TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE PAGE-COUNTER OF RPT TO WS-PC.
           MOVE LINE-COUNTER OF RPT TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           DISPLAY WS-PC-E.
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
