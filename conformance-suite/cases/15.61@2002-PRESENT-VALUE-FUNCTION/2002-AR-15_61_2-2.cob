      *>--- conformance-case
      *> id: 2002-AR-15_61_2-2
      *> rules: [2002-AR-15.61.2-2, 2014-RV-15.69.3-1,
      *>    2014-AR-15.69.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.61.2 AR2 (PRESENT-VALUE function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RESULT PIC 999.
       01  WS-RESULT-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION PRESENT-VALUE(-0.5, 50) TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           MOVE FUNCTION PRESENT-VALUE(1, 200) TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           MOVE FUNCTION PRESENT-VALUE(0, 100) TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           STOP RUN.
