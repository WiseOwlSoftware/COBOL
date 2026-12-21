      *>--- conformance-case
      *> id: SR-7_2_4_3-8
      *> rules: [SR-7.2.4.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.4.3 SR8 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPCONT.
       PROCEDURE DIVISION.
           REPLACE ==SHOW-IT== BY ==DISPLAY "ABCDEFGHIJKLMNOPQRSTUVWXYZ0
      -    "123"==.
           SHOW-IT
           STOP RUN.
