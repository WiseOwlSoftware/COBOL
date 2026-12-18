      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3_1-p1
      *> rules: [2002-SR-8.3.1.1.3.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.3.1 p1 (Reserved words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REQWORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 7.
       01 WS-B PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT 1 FROM WS-A GIVING WS-B.
           DISPLAY WS-B.
           STOP RUN.
