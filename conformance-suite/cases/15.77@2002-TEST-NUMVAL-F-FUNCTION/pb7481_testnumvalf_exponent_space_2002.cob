      *>--- conformance-case
      *> id: pb7481_testnumvalf_exponent_space_2002
      *> rules: [2002-RV-15.77.3-1, 2002-AR-15.56.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7481 - at 2002 a space inside a NUMVAL-F exponent ends
      *> it. §2002:15.56.2 AR1's figure admits a space before and after n
      *> ("[ space ] n [ space ]") and nowhere inside it, and 2002 has no
      *> rule that ignores other embedded spaces; that rule
      *> (§2014:15.64.2 AR5) is COBOL-2014's. TEST-NUMVAL-F answers the
      *> position of the first character in error (§2002:15.77.3 RV1 b).
      *> Expected (positions 1-based):
      *>   A TEST-NUMVAL-F("1E+1 234")  -> 6, the '2' after the space
      *>   B TEST-NUMVAL-F("1E + 1 2")  -> 8
      *>   C TEST-NUMVAL-F("1E+12 ")    -> 0, the trailing space
      *>   D TEST-NUMVAL-F("1E+ 12")    -> 0, the space before n
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7481.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TEST-NUMVAL-F("1E+1 234") TO R
           IF R = 6 DISPLAY "A OK" ELSE DISPLAY "A BAD" END-IF
           MOVE FUNCTION TEST-NUMVAL-F("1E + 1 2") TO R
           IF R = 8 DISPLAY "B OK" ELSE DISPLAY "B BAD" END-IF
           MOVE FUNCTION TEST-NUMVAL-F("1E+12 ") TO R
           IF R = 0 DISPLAY "C OK" ELSE DISPLAY "C BAD" END-IF
           MOVE FUNCTION TEST-NUMVAL-F("1E+ 12") TO R
           IF R = 0 DISPLAY "D OK" ELSE DISPLAY "D BAD" END-IF
           STOP RUN.
