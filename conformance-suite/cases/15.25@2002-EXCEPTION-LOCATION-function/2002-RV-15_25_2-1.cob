      *>--- conformance-case
      *> id: 2002-RV-15_25_2-1
      *> rules: [2002-RV-15.25.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.25.2 RV1 (EXCEPTION-LOCATION function). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> WITH LOCATION: without it the value is fixed only when the
      *> implementor does not save the location (§2002:15.25.2 RV1);
      *> with it RV2 gives one space or the location string.
       >>TURN EC-SIZE CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X     PIC 9 VALUE 9.
       01 WS-LEN   PIC 9(9) VALUE 0.
       01 WS-SP    PIC X VALUE 'N'.
       PROCEDURE DIVISION.
           ADD 5 TO WS-X
               ON SIZE ERROR DISPLAY 'SIZE ERROR'
           END-ADD
           MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION)
               TO WS-LEN
           IF FUNCTION EXCEPTION-LOCATION = SPACE
               MOVE 'Y' TO WS-SP
           END-IF
           IF WS-LEN > 0
               DISPLAY 'NONEMPTY'
           ELSE
               DISPLAY 'EMPTY'
           END-IF
           IF WS-SP = 'Y' AND WS-LEN NOT = 1
               DISPLAY 'INCONSISTENT'
           ELSE
               DISPLAY 'CONSISTENT'
           END-IF
           STOP RUN.
