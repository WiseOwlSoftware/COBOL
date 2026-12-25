      *>--- conformance-case
      *> id: 2002-AR-15_18_2-1
      *> rules: [2002-AR-15.18.2-1, 2014-AR-15.20.2-2, 2014-FMT-15.20.1,
      *>    2002-FMT-15.18.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.18.2 AR1 (DATE-TO-YYYYMMDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYMD1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RESULT PIC 9(8).
       01 WS-TEST   PIC 9.
       01  WS-RESULT-E PIC ZZZZZZZ9.
       01  WS-TEST-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION DATE-TO-YYYYMMDD (850101 50 2000)
             TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           MOVE FUNCTION DATE-TO-YYYYMMDD (100715 50 2000)
             TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           MOVE FUNCTION DATE-TO-YYYYMMDD (991399 50 2000)
             TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           MOVE FUNCTION TEST-DATE-YYYYMMDD (WS-RESULT)
             TO WS-TEST
           MOVE WS-TEST TO WS-TEST-E
           DISPLAY WS-TEST-E
           STOP RUN.
