      *>--- conformance-case
      *> id: 2002-SR-11_8_2-1
      *> rules: [2002-SR-11.8.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.2 SR1 (OPTIONS paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTTEST.
       OPTIONS.
       PROCEDURE DIVISION.
           DISPLAY "OPTIONS OK".
           STOP RUN.
