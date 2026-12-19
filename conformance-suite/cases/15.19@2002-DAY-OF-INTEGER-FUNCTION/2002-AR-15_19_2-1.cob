      *>--- conformance-case
      *> id: 2002-AR-15_19_2-1
      *> rules: [2002-AR-15.19.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.19.2 AR1 (DAY-OF-INTEGER function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOIARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RESULT PIC 9(7).
       01 WS-ARG    PIC 9(7).
       01  WS-RESULT-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION DAY-OF-INTEGER (1) TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           MOVE FUNCTION DAY-OF-INTEGER (365) TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           MOVE FUNCTION DAY-OF-INTEGER (366) TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           MOVE 3067671 TO WS-ARG
           MOVE FUNCTION DAY-OF-INTEGER (WS-ARG) TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           STOP RUN.
