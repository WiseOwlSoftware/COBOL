      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2_7-p1
      *> rules: [2002-GR-8.3.1.1.2.7-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2.7 p1 (System-names). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: A feature-name identifies a feature of an
      *> input-output device. The test names C01, an implementor-name,
      *> so its acceptance rests on the implementor; what the text
      *> leaves to the implementor, which this test does not show:
      *> System-names such as feature-names (8.3.1.1.2.7) are
      *> implementor-defined: the 2002 text defines no feature-name, so
      *> whether C01 or any other name exists, and what it means, is
      *> left open; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEATNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "FEATURE OK"
           STOP RUN.
