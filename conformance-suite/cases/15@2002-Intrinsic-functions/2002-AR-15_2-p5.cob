      *>--- conformance-case
      *> id: 2002-AR-15_2-p5
      *> rules: [2002-AR-15.2-p5, 2014-AR-15.3-p8]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.2 p5 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:15.2 p5: ALL subscripts enumerate left to right with the
      *> rightmost ALL varying fastest; an ALL over an OCCURS DEPENDING
      *> ON table ranges over the object's value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  TR OCCURS 2 TIMES.
               10  TC PIC 9 OCCURS 3 TIMES.
       01  CNT PIC 9 VALUE 2.
       01  OD.
           05  OE PIC 99 OCCURS 1 TO 5 TIMES DEPENDING ON CNT.
       01  R  PIC 9.
       PROCEDURE DIVISION.
           MOVE 4 TO TC (1 1)
           MOVE 5 TO TC (1 2)
           MOVE 9 TO TC (1 3)
           MOVE 1 TO TC (2 1)
           MOVE 6 TO TC (2 2)
           MOVE 7 TO TC (2 3)
           COMPUTE R = FUNCTION ORD-MAX (TC (ALL ALL))
           DISPLAY "MAX2=" R
           COMPUTE R = FUNCTION ORD-MIN (TC (ALL ALL))
           DISPLAY "MIN2=" R
           COMPUTE R = FUNCTION ORD-MAX (TC (ALL 2))
           DISPLAY "COL=" R
           COMPUTE R = FUNCTION ORD-MAX (TC (2 ALL))
           DISPLAY "ROW=" R
           MOVE 5 TO CNT
           MOVE 5 TO OE (1)
           MOVE 9 TO OE (2)
           MOVE 99 TO OE (3)
           MOVE 99 TO OE (4)
           MOVE 99 TO OE (5)
           MOVE 2 TO CNT
           COMPUTE R = FUNCTION ORD-MAX (OE (ALL))
           DISPLAY "ODO=" R
           STOP RUN.
