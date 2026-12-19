      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_15-legal
      *> rules: [2002-RV-15.5-T22.15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 15 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: DAY-TO-YYYYDDD converts YYnnn to YYYYnnn; window
      *> 1990+50=2040 gives 1941-2040, so 95001->1995001,
      *> 10032->2010032, 40365->2040365; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYYYYW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-E PIC Z(6)9.
       PROCEDURE DIVISION.
           COMPUTE WS-E =
               FUNCTION DAY-TO-YYYYDDD (95001, 50, 1990)
           DISPLAY WS-E
           COMPUTE WS-E =
               FUNCTION DAY-TO-YYYYDDD (10032, 50, 1990)
           DISPLAY WS-E
           COMPUTE WS-E =
               FUNCTION DAY-TO-YYYYDDD (40365, 50, 1990)
           DISPLAY WS-E
           STOP RUN.
