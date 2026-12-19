      *>--- conformance-case
      *> id: AR-15_83_3-2
      *> rules: [AR-15.83.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.83.3 AR2 (SMALLEST-ALGEBRAIC function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: the expected output. "The value returned is
      *> equal to the positive algebraic value of smallest finite
      *> magnitude that may be used to increment argument-1"
      *> (§2023:15.83.4 RV2): +1 for S9(3) and +0.1 for S99V9, edited by
      *> -9(3) and -99.9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SMALG.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A    PIC S9(3) VALUE 5.
       01 WS-B    PIC S99V9 VALUE 1.5.
       01 WS-OUTA PIC -9(3).
       01 WS-OUTB PIC -99.9.
       PROCEDURE DIVISION.
           MOVE FUNCTION SMALLEST-ALGEBRAIC(WS-A) TO WS-OUTA
           DISPLAY WS-OUTA
           MOVE FUNCTION SMALLEST-ALGEBRAIC(WS-B) TO WS-OUTB
           DISPLAY WS-OUTB
           STOP RUN.
