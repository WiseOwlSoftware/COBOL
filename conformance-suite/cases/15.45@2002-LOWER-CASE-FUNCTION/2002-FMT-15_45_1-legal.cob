      *>--- conformance-case
      *> id: 2002-FMT-15_45_1-legal
      *> rules: [2002-FMT-15.45.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.45.1 (LOWER-CASE function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IN  PIC X(10) VALUE "HeLLo 123Z".
       01 WS-OUT PIC X(10).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOWER-CASE ( WS-IN ) TO WS-OUT
           DISPLAY WS-OUT
           DISPLAY FUNCTION LOWER-CASE ( "ABC-xyz" )
           STOP RUN.
