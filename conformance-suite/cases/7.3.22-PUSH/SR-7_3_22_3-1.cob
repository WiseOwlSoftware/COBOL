      *>--- conformance-case
      *> id: SR-7_3_22_3-1
      *> rules: [SR-7.3.22.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.22.3 SR1 (PUSH directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PUSHSRC.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE"
       >>PUSH SOURCE
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE-PART"
       >>POP SOURCE
000100*    BACK IN FIXED FORM: SEQUENCE AREA AND INDICATOR APPLY AGAIN
000200     DISPLAY "FIXED-PART"
           STOP RUN.
