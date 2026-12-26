      *>--- conformance-case
      *> id: 2002-AR-15_41_2-2
      *> rules: [2002-AR-15.41.2-2, 2014-AR-15.48.2-2, AR-15.52.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:15.41.2 AR2 (LOCALE-DATE function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE PIC X(8) VALUE "20000229".
       01 WS-RES  PIC X(80).
       PROCEDURE DIVISION.
           MOVE SPACES TO WS-RES
           MOVE FUNCTION LOCALE-DATE(WS-DATE) TO WS-RES
           IF WS-RES NOT = SPACES
               DISPLAY "FORMATTED"
           ELSE
               DISPLAY "BLANK"
           END-IF
           DISPLAY WS-DATE
           STOP RUN.
