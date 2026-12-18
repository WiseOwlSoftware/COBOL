      *>--- conformance-case
      *> id: 2002-FMT-15_78_1
      *> rules: [2002-FMT-15.78.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.78.1 (UPPER-CASE function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * UPPER-CASE FUNCTION TEST
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IN PIC X(15) VALUE "Hello, World 12".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION UPPER-CASE ( WS-IN ).
           DISPLAY FUNCTION UPPER-CASE ( "abc-XyZ" ).
           STOP RUN.
