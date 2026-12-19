      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_5_2-p1
      *> rules: [2002-GR-8.8.4.1.5.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.5.2 p1 (Switch-status condition). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 8.8.4.1.5.2 p1: true if the switch is set to the
      *> specified position corresponding to condition-name-1; the
      *> switch exists only through an implementor-name; what the text
      *> leaves to the implementor, which this test does not show:
      *> Switches are reached only through implementor-name in
      *> SPECIAL-NAMES (8.3.1.1.2 p1); SWITCH-1, its existence and
      *> whether SET can change it are the implementor's, so no portable
      *> program can name a switch; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWTEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SWITCH-STATUS NEEDS AN IMPLEMENTOR-NAME"
           STOP RUN.
