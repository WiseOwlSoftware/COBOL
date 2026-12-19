      *>--- conformance-case
      *> id: 2002-GR-12_2_6_3-4
      *> rules: [2002-GR-12.2.6.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.3 GR4 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR8: 'The implementor shall specify the names that
      *> are available for switch-name-1'; GR4: 'The implementor defines
      *> the scope ... of each external switch'; what the text leaves to
      *> the implementor, which this test does not show: GR4 leaves the
      *> scope of each switch and any outside facility that changes it
      *> to the implementor. SR8 and GR3 leave which switch-names exist
      *> and which a SET may reference. SWITCH-1 need not exist or be
      *> settable; by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. EXTSW.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600 DATA DIVISION.
000700 WORKING-STORAGE SECTION.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     DISPLAY "OK"
001100     STOP RUN.
