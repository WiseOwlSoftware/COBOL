      *>--- conformance-case
      *> id: 2002-GR-12_2_6_3-3
      *> rules: [2002-GR-12.2.6.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.3 GR3 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR3: status of an external switch may be altered
      *> by SET mnemonic-name; SR8: implementor shall specify the names
      *> available for switch-name-1; what the text leaves to the
      *> implementor, which this test does not show: SR8 'The
      *> implementor shall specify the names that are available for
      *> switch-name-1' and GR3 'The implementor defines which external
      *> switches may be referenced by the SET statement' leave open
      *> whether SWITCH-1 exists and is settable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWSET.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SWITCH NAMES ARE IMPLEMENTOR-DEFINED"
           STOP RUN.
