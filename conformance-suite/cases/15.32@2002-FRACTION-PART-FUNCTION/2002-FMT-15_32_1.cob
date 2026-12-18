      *>--- conformance-case
      *> id: 2002-FMT-15_32_1
      *> rules: [2002-FMT-15.32.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.32.1 (FRACTION-PART function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FRACPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9V99 VALUE 3.75.
       01 WS-R PIC 9V99 VALUE 0.
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION FRACTION-PART ( WS-A )
           DISPLAY "FRACTION-PART ACCEPTED"
           STOP RUN.
