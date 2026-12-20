      *>--- conformance-case
      *> id: 2002-RV-15_20-p1
      *> rules: [2002-RV-15.20-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.20 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYWIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RESULT PIC 9(7).
       01  WS-RESULT-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-RESULT =
               FUNCTION DAY-TO-YYYYDDD (50123, 50, 2000)
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           COMPUTE WS-RESULT =
               FUNCTION DAY-TO-YYYYDDD (51001, 50, 2000)
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           COMPUTE WS-RESULT =
               FUNCTION DAY-TO-YYYYDDD (99365, 10, 1990)
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           STOP RUN.
