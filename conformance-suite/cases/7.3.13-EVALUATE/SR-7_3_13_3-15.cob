      *>--- conformance-case
      *> id: SR-7_3_13_3-15
      *> rules: [SR-7.3.13.3-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.3 SR15 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: boolean-expression-1 of Format 1 is a
      *> compile-time boolean expression, whose "operands shall be
      *> boolean literals" (§2023:7.3.7.2 SR1); LEVELX > 1 and TRUE are
      *> not. The second directive selects on B"1" B-AND B"0".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       >>DEFINE LEVELX AS 2
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE TRUE
       >>WHEN LEVELX = 1
           DISPLAY "ONE"
       >>WHEN LEVELX = 2
           DISPLAY "TWO"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
       >>EVALUATE B"1" B-AND B"0"
       >>WHEN B"1"
           DISPLAY "ONE"
       >>WHEN B"0"
           DISPLAY "ZERO"
       >>END-EVALUATE
           STOP RUN.
