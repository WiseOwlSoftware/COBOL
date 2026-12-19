      *>--- conformance-case
      *> id: SR-6_2_3_2-6
      *> rules: [SR-6.2.3.2-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.2.3.2 SR6 (Floating indicators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTLIT.
       PROCEDURE DIVISION.
           DISPLAY "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz
      -    "0123".
           STOP RUN.
