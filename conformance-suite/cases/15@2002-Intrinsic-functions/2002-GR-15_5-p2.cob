      *>--- conformance-case
      *> id: 2002-GR-15_5-p2
      *> rules: [2002-GR-15.5-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFTYPES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C    PIC X.
       01 WS-N    PIC 99.
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX("A" "C" "B") TO WS-C
           DISPLAY WS-C
           COMPUTE WS-N = FUNCTION MOD(17 5) + FUNCTION LENGTH("HELLO")
           DISPLAY WS-N
           DISPLAY FUNCTION UPPER-CASE("abc")
           STOP RUN.
