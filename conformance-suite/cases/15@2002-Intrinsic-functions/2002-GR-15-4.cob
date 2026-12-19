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
       01  WS-MAX-E PIC X.
       01  WS-ORD-E PIC X.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION MAX(3 7 5) TO WS-MAX
           MOVE WS-MAX TO WS-MAX-E
           DISPLAY WS-MAX-E
           MOVE FUNCTION MAX(3 2 1) TO WS-MAX
           MOVE WS-MAX TO WS-MAX-E
           DISPLAY WS-MAX-E
           MOVE FUNCTION ORD-MAX(3 7 5) TO WS-ORD
           MOVE WS-ORD TO WS-ORD-E
           DISPLAY WS-ORD-E
           MOVE FUNCTION LENGTH("HELLO") TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           MOVE FUNCTION UPPER-CASE("abc") TO WS-UP
           DISPLAY WS-UP
           STOP RUN.
