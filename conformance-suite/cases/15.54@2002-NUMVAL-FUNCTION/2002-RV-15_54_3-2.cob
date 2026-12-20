      *>--- conformance-case
      *> id: 2002-RV-15_54_3-2
      *> rules: [2002-RV-15.54.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.54.3 RV2 (NUMVAL function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVAL31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(31).
       01  WS-N-E PIC ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION NUMVAL("1234567890123456789012345678901")
             TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
