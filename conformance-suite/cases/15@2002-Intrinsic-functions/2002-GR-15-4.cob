      *>--- conformance-case
      *> id: 2002-GR-15-4
      *> rules: [2002-GR-15-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15 GR4 (Intrinsic functions). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNARGS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MAX    PIC 9.
       01 WS-LEN    PIC 99.
       01 WS-ORD    PIC 9.
       01 WS-UP     PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION MAX(3 7 5) TO WS-MAX
           DISPLAY WS-MAX
           MOVE FUNCTION MAX(3 2 1) TO WS-MAX
           DISPLAY WS-MAX
           MOVE FUNCTION ORD-MAX(3 7 5) TO WS-ORD
           DISPLAY WS-ORD
           MOVE FUNCTION LENGTH("HELLO") TO WS-LEN
           DISPLAY WS-LEN
           MOVE FUNCTION UPPER-CASE("abc") TO WS-UP
           DISPLAY WS-UP
           STOP RUN.
