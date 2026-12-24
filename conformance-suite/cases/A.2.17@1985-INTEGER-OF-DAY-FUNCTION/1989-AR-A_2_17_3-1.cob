      *>--- conformance-case
      *> id: 1989-AR-A_2_17_3-1
      *> rules: [1989-AR-A.2.17.3-1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.17.3 AR1 (THE INTEGER-OF-DAY FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IODAY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W  PIC 9(7).
       01  W-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE W = FUNCTION INTEGER-OF-DAY (1601001).
           MOVE W TO W-E
           DISPLAY W-E.
           COMPUTE W = FUNCTION INTEGER-OF-DAY (1602001).
           MOVE W TO W-E
           DISPLAY W-E.
           STOP RUN.
