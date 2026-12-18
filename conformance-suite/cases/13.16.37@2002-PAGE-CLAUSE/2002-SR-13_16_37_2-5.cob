      *>--- conformance-case
      *> id: 2002-SR-13_16_37_2-5
      *> rules: [2002-SR-13.16.37.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.37.2 SR5 (PAGE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGELIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REP-FILE ASSIGN TO "REPOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REP-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 9(4).
       01  WS-PC PIC 9(4).
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 9999 LINES.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REP-FILE
           INITIATE RPT
           PERFORM 3 TIMES
               GENERATE DET-LINE
           END-PERFORM
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           DISPLAY "LINE " WS-LC
           DISPLAY "PAGE " WS-PC
           TERMINATE RPT
           CLOSE REP-FILE
           STOP RUN.
