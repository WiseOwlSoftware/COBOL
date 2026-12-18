      *>--- conformance-case
      *> id: 2002-GR-7_2_18_2-1
      *> rules: [2002-GR-7.2.18.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.18.2 GR1 (SOURCE FORMAT directive). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCFMT.
       PROCEDURE DIVISION.
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE"                                                            "-TAIL"
  DISPLAY "FREE AGAIN"
>>SOURCE FORMAT IS FIXED
000700     DISPLAY "FIXED FORM"
000800     STOP RUN.
