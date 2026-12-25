      *>--- conformance-case
      *> id: SR-6_3_5-1
      *> rules: [SR-6.3.5-1, SR-6.3.1-p4, GR-6.2.2-T1.3, SR-6.3.5-p4,
      *>    GR-6.2.1-p1, SR-6.3.1-p1, GR-6.3.3-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:6.3.5 SR1 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTLIT.
       PROCEDURE DIVISION.
           DISPLAY "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz
      -    "123".
           STOP RUN.
