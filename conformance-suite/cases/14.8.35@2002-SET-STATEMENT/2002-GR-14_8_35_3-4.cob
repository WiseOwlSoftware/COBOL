      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-4
      *> rules: [2002-GR-14.8.35.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.3 GR4 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR4: status of each external switch associated
      *> with mnemonic-name-1 is modified ... on status if ON ... off
      *> status if OFF; reachable only via an implementor-name; what the
      *> text leaves to the implementor, which this test does not show:
      *> SR5: 'The implementor defines which external switches may be
      *> referenced by the SET statement.' SWITCH-1 is an
      *> implementor-name that an implementation need not define, nor
      *> allow SET on. Whether any switch is settable is left open
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.1-140); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSW.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SWITCH SET NOT PORTABLE"
           STOP RUN.
