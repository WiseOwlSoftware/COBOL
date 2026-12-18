      *>--- conformance-case
      *> id: 2002-RV-15_47-T1_6
      *> rules: [2002-RV-15.47-T1.6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47 Table 1 row 6 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXMIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A    PIC 9V9 VALUE 2.5.
       01 WS-I    PIC 9   VALUE 2.
       01 WS-E    PIC 9.9.
       PROCEDURE DIVISION.
           COMPUTE WS-E = FUNCTION MAX (1, WS-A, WS-I)
           DISPLAY WS-E
           COMPUTE WS-E = FUNCTION MIN (3, 1.5, WS-I)
           DISPLAY WS-E
           COMPUTE WS-E = FUNCTION MAX (WS-I, 1.5) + 0.5
           DISPLAY WS-E
           STOP RUN.
