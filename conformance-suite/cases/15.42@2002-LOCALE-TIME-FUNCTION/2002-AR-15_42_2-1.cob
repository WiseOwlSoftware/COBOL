      *>--- conformance-case
      *> id: 2002-AR-15_42_2-1
      *> rules: [2002-AR-15.42.2-1, 2014-AR-15.49.2-1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:15.42.2 AR1 (LOCALE-TIME function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LTIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TIME PIC X(6) VALUE "123456".
       01 WS-OUT  PIC X(80).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-TIME(WS-TIME) TO WS-OUT
           DISPLAY "ALPHANUMERIC ITEM ARGUMENT OK"
           MOVE FUNCTION LOCALE-TIME("235959") TO WS-OUT
           DISPLAY "ALPHANUMERIC LITERAL ARGUMENT OK"
           STOP RUN.
