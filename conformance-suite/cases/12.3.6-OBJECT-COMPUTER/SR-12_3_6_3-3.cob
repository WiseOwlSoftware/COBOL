      *>--- conformance-case
      *> id: SR-12_3_6_3-3
      *> rules: [SR-12.3.6.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:12.3.6.3 SR3 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LOCCLS.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 OBJECT-COMPUTER.
000600     CHARACTER CLASSIFICATION IS MY-LOC.
000700 SPECIAL-NAMES.
000800     LOCALE MY-LOC IS SUITE-LOCALE.
000900 DATA DIVISION.
001000 WORKING-STORAGE SECTION.
001100 01  WS-DIG PIC X(3) VALUE "123".
001200 01  WS-ALP PIC X(3) VALUE "ABC".
001300 PROCEDURE DIVISION.
001400     IF WS-DIG IS NUMERIC
001500         DISPLAY "DIGITS NUMERIC"
001600     ELSE
001700         DISPLAY "DIGITS NOT NUMERIC"
001800     END-IF
001900     IF WS-ALP IS NUMERIC
002000         DISPLAY "LETTERS NUMERIC"
002100     ELSE
002200         DISPLAY "LETTERS NOT NUMERIC"
002300     END-IF
002400     STOP RUN.
