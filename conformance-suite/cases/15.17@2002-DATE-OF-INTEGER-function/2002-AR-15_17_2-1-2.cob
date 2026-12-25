      *>--- conformance-case
      *> id: 2002-AR-15_17_2-1-2
      *> rules: [2002-AR-15.17.2-1, AR-15.22.3-1, 2014-AR-15.19.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> requires: [A.3-46, A.4.12]
      *>---
      *> §2002:15.17.2 AR1 (DATE-OF-INTEGER function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOIB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(8) VALUE 0.
       01 N PIC S9(8) VALUE 0.
       01 R-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 3067671 TO N
           COMPUTE R = FUNCTION DATE-OF-INTEGER(N)
           MOVE R TO R-E
           DISPLAY R-E
           DISPLAY "OVER"
           MOVE 3067672 TO N
           COMPUTE R = FUNCTION DATE-OF-INTEGER(N)
           DISPLAY "ZERO"
           MOVE 0 TO N
           COMPUTE R = FUNCTION DATE-OF-INTEGER(N)
           DISPLAY "NEG"
           MOVE -5 TO N
           COMPUTE R = FUNCTION DATE-OF-INTEGER(N)
           STOP RUN.
