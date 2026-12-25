      *>--- conformance-case
      *> id: SR-7_3_6_2-1
      *> rules: [SR-7.3.6.2-1, SR-7.3.6.1-p1, GR-7.3.6.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.6.2 SR1 (Compile-time arithmetic expressions). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if an operator, a unary sign or a parenthesis of a
      *> compile-time arithmetic expression is refused, or evaluated
      *> from left to right (20 for 13).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTARITH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-ONE CONSTANT AS 7 + 3 * 2.
       01  C-TWO CONSTANT AS (20 - 2) / 3.
       01  C-THR CONSTANT AS - 4 + 10 - (2 * 3).
       01  W-ONE PIC 99.
       01  W-TWO PIC 99.
       01  W-THR PIC 99.
       01  W-X   PIC XX.
       PROCEDURE DIVISION.
           MOVE C-ONE TO W-ONE
           MOVE C-TWO TO W-TWO
           MOVE C-THR TO W-THR
           MOVE W-ONE TO W-X
           DISPLAY W-X
           MOVE W-TWO TO W-X
           DISPLAY W-X
           MOVE W-THR TO W-X
           DISPLAY W-X
           STOP RUN.
