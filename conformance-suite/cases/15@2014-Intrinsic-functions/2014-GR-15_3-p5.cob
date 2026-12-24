      *>--- conformance-case
      *> id: 2014-GR-15_3-p5
      *> rules: [2014-GR-15.3-p5]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.3 p5 (Intrinsic functions). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r34 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX PIC 9 VALUE 5.
       01 T.
          05 E PIC S9 OCCURS 3 VALUE -4.
       01 R PIC 9(3)V99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT
               EC-ARGUMENT-FUNCTION.
       H-1.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           COMPUTE R = FUNCTION SQRT (E (IX))
           DISPLAY "DONE"
           STOP RUN.
