      *>--- conformance-case
      *> id: 2014-GR-13_18_41_3-4
      *> rules: [2014-GR-13.18.41.3-4, 2002-GR-13.16.39.3-4,
      *>    GR-13.18.41.4-4, GR-13.18.41.4-5, 2002-GR-13.16.39.3-5,
      *>    2014-GR-13.18.41.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.41.3 GR4 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWG4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAG PIC X VALUE "N".
       01 D1 PIC X(3) VALUE "OLD".
       01 R.
          05 F1 PIC X(3) VALUE "ABC" PRESENT WHEN FLAG = "Y"
             DESTINATION IS D1.
       PROCEDURE DIVISION.
           VALIDATE F1
           DISPLAY D1
           MOVE "Y" TO FLAG
           VALIDATE F1
           DISPLAY D1
           STOP RUN.
