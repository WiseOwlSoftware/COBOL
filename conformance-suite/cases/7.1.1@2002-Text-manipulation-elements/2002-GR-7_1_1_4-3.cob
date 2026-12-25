      *>--- conformance-case
      *> id: 2002-GR-7_1_1_4-3
      *> rules: [2002-GR-7.1.1.4-3, 2014-GR-7.2.1.4-p1, GR-7.2.2.5-3,
      *>    2014-GR-7.2.1.4-3, GR-7.2.2.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:7.1.1.4 GR3 (Text manipulation elements). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ONE-MSGW PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           REPLACE ==MSGW== BY =="ABC"==.
           DISPLAY MSGW
           DISPLAY ONE-MSGW
           STOP RUN.
