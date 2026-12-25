      *>--- conformance-case
      *> id: GR-7_3_6_3-1
      *> rules: [GR-7.3.6.3-1, SR-7.3.6.1-p1, 2014-GR-7.3.5.2-1,
      *>    2014-SR-7.3.5-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.6.3 GR1 (Compile-time arithmetic expressions). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTARITH.
       >>DEFINE CV-A AS 2 + 3 * 4
       >>DEFINE CV-B AS (2 + 3) * 4
       >>DEFINE CV-C AS 10 - 4 - 3
       PROCEDURE DIVISION.
       >>IF CV-A = 14
           DISPLAY "A IS 14"
       >>ELSE
           DISPLAY "A IS NOT 14"
       >>END-IF
       >>IF CV-B = 20
           DISPLAY "B IS 20"
       >>ELSE
           DISPLAY "B IS NOT 20"
       >>END-IF
       >>IF CV-C = 3
           DISPLAY "C IS 3"
       >>ELSE
           DISPLAY "C IS NOT 3"
       >>END-IF
           STOP RUN.
