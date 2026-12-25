      *>--- conformance-case
      *> id: 2002-GR-8_5_2_9-6
      *> rules: [2002-GR-8.5.2.9-6, 2014-GR-8.5.2.10-6, GR-8.5.2.12-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.5.2.9 GR6 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: The suite's portability
      *> rules forbid DISPLAYing an unedited numeric item. DISPLAY N
      *> shows PIC 99 directly, and its device form is the
      *> implementor's; it must go through a numeric-edited item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC Z9.9.
       01 N PIC 99.
       01 NE PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION NUMVAL("12.5") TO ED
           DISPLAY "[" ED "]"
           COMPUTE N = FUNCTION MAX(1.5 2.5) * 2
           MOVE N TO NE
           DISPLAY "[" NE "]"
           STOP RUN.
