      *>--- conformance-case
      *> id: 2002-FMT-15_25_1-legal
      *> rules: [2002-FMT-15.25.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.25.1 (EXCEPTION-LOCATION function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LOC PIC X(100).
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-LOCATION TO WS-LOC
           DISPLAY "EXCEPTION-LOCATION REFERENCED"
           STOP RUN.
