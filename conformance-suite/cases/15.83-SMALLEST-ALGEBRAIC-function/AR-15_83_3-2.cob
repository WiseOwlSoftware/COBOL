      *>--- conformance-case
      *> id: AR-15_83_3-2
      *> rules: [AR-15.83.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.83.3 AR2 (SMALLEST-ALGEBRAIC function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
