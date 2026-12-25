      *>--- conformance-case
      *> id: 1985-FMT-IV_6_2_3_1
      *> rules: [1985-FMT-IV.6.2.3.1, 1985-FMT-VI.4.3.2,
      *>    1985-FMT-XV.2.1.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.6.2.3.1 (Structure). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from the audit's
      *> draft, confirmed by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENVSTR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
       OBJECT-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ENV OK".
           STOP RUN.
