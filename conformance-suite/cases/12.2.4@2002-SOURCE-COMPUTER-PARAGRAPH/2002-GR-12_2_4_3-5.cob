      *>--- conformance-case
      *> id: 2002-GR-12_2_4_3-5
      *> rules: [2002-GR-12.2.4.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.4.3 GR5 (SOURCE-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTEST.
       PROCEDURE DIVISION.
           DISPLAY "START".
      D    DISPLAY "DEBUG".
           DISPLAY "END".
           STOP RUN.
