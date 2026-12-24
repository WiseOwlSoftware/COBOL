*>--- conformance-case
*> id: float_88
*> rules: []
*> accept: [2002]
*> requires: [2002-B.3-5]
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLT88.
      *> A level-88 condition with a fractional VALUE on a FLOAT-LONG item
      *> compares by algebraic value, not a truncated one: the rules are those
      *> of a relation condition, a range includes its end values
      *> (§2002:8.8.4.1.4.2 GR1, GR2). 0.5 is exact in any floating format;
      *> 2.3 lies inside 1.5 THRU 2.5 and 1.2 outside it in any format.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-H USAGE FLOAT-LONG.
          88 IS-HALF VALUE 0.5.
          88 IN-RANGE VALUE 1.5 THRU 2.5.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 0.5 TO WS-H.
           IF IS-HALF DISPLAY "HALF" ELSE DISPLAY "NOHALF".
           MOVE 2.3 TO WS-H.
           IF IN-RANGE DISPLAY "IN" ELSE DISPLAY "OUT".
           MOVE 1.2 TO WS-H.
           IF IN-RANGE DISPLAY "IN2" ELSE DISPLAY "OUT2".
           STOP RUN.
