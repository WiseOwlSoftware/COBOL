      *>--- conformance-case
      *> id: 2002-SR-13_16_37_2-5
      *> rules: [SR-13.18.39.3-5, 2002-SR-13.16.37.2-5,
      *>    2014-SR-13.18.39.2-5]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.37.2 SR5 (PAGE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: SR5:
      *> "Integer-1 shall not exceed 9999." PAGE LIMIT 9999 is legal; 3
      *> DETAIL lines at LINE PLUS 1 leave LINE-COUNTER 3 on page 1. But
      *> WS-LC/WS-PC are unedited numerics DISPLAYed; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.39.3 SR5: 9999 is the largest page limit. Fails if
      *> it is refused, or divides the page after fewer lines.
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
       01  WS-LC PIC ZZZ9.
       01  WS-PC PIC ZZZ9.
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
