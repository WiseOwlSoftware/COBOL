      *>--- conformance-case
      *> id: 2002-GR-6_2_7-p3
      *> rules: [2002-GR-6.2.7-p3, 2002-GR-6.1.1-T1.3, 2002-GR-6.2.7-p1,
      *>    2002-GR-6.4-5, 2002-GR-7-p7]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:6.2.7 p3 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE".
      D    DISPLAY "DEBUG".
           DISPLAY "AFTER".
           STOP RUN.
