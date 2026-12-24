      *>--- conformance-case
      *> id: 2014-RV-15_29_2-3
      *> rules: [2014-RV-15.29.2-3]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.29.2 RV3 (EXCEPTION-STATEMENT function). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13NAMES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9 OCCURS 3 TIMES INDEXED BY WX.
       01 WS-I PIC 9 VALUE 7.
       01 WS-R PIC 9 VALUE 0.
       01 WS-S PIC X(9) VALUE "AB".
       01 WS-D PIC X(9).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           DISPLAY "[" FUNCTION EXCEPTION-STATEMENT "]".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE WS-E (WS-I) TO WS-R.
           ADD WS-E (WS-I) TO WS-R.
           SUBTRACT WS-E (WS-I) FROM WS-R.
           MULTIPLY WS-E (WS-I) BY WS-R.
           DIVIDE WS-E (WS-I) INTO WS-R.
           COMPUTE WS-R = WS-E (WS-I).
           IF WS-E (WS-I) = 1 CONTINUE END-IF.
           EVALUATE WS-E (WS-I) WHEN 1 CONTINUE END-EVALUATE.
           DISPLAY WS-E (WS-I).
           SET WX TO WS-E (WS-I).
           STRING WS-E (WS-I) DELIMITED BY SIZE INTO WS-D.
           UNSTRING WS-S INTO WS-E (WS-I).
           INSPECT WS-E (WS-I) REPLACING ALL "1" BY "2".
           INITIALIZE WS-E (WS-I).
           PERFORM WS-E (WS-I) TIMES CONTINUE END-PERFORM.
           CALL "NOSUB" USING WS-E (WS-I).
           GO P-A P-B DEPENDING ON WS-E (WS-I).
           DISPLAY "END".
           STOP RUN.
       P-A.
           STOP RUN.
       P-B.
           STOP RUN.
