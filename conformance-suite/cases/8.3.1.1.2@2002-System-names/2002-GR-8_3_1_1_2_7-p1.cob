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
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEATNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS CHANNEL-ONE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "FEATURE OK"
           STOP RUN.
