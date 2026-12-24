      *>--- conformance-case
      *> id: 2014-GR-13_18_41_3-5
      *> rules: [2014-GR-13.18.41.3-5]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.41.3 GR5 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWG5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SW PIC X VALUE "N".
       01 D2 PIC X(3) VALUE "OLD".
       01 REC.
          05 F0 PIC X DESTINATION IS SW.
          05 F2 PIC X(3) PRESENT WHEN SW = "Y"
                DESTINATION IS D2.
       PROCEDURE DIVISION.
           MOVE "YABC" TO REC
           VALIDATE REC
           DISPLAY SW D2
           VALIDATE REC
           DISPLAY SW D2
           STOP RUN.
