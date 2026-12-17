      *>--- conformance-case
      *> id: 2002-GR-6_1_1-T1_4
      *> rules: [2002-GR-6.1.1-T1.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.1.1 Table 1 row 4 (Indicators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
           DISPLAY "NORMAL LINE"
      d    DISPLAY "DEBUG LINE"
           STOP RUN.
