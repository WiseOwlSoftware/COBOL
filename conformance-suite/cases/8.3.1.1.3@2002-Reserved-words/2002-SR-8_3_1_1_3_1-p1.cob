      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3_1-p1
      *> rules: [2002-SR-8.3.1.1.3.1-p1, SR-8.3.2.4.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.3.1 p1 (Reserved words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Required word FROM is present, so SUBTRACT 1 FROM WS-A GIVING
      *> WS-B gives WS-B = 6, but the test DISPLAYs WS-B, an unedited
      *> numeric item, which the suite's rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:8.3.2.4.2 p1 is the same rule. Fails if the format with
      *> its required words is refused or read as another one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REQWORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 7.
       01 WS-B PIC 9(3) VALUE 0.
       01 WS-E PIC 999.9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT 1 FROM WS-A GIVING WS-B.
           MOVE WS-B TO WS-E.
           DISPLAY WS-E.
           STOP RUN.
