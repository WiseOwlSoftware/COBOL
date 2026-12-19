      *>--- conformance-case
      *> id: 2002-FMT-8_8_4_1_5_1
      *> rules: [2002-FMT-8.8.4.1.5.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.5.1 (Switch-status condition). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: True if the switch is set to the specified
      *> position corresponding to condition-name-1; the switch is
      *> reached only through an implementor-name in SPECIAL-NAMES; what
      *> the text leaves to the implementor, which this test does not
      *> show: SPECIAL-NAMES ties a switch to a program only through
      *> implementor-name-1 (§8.3.1.1.2). Which switches exist, their
      *> names (SWITCH-1) and whether a program may SET them are left to
      *> the implementor; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SWSTAT.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     DISPLAY "NO PORTABLE SWITCH"
000600     STOP RUN.
