      *>--- conformance-case
      *> id: 2002-GR-8_5_2_9-6
      *> rules: [2002-GR-8.5.2.9-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.9 GR6 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC Z9.9.
       01 N PIC 99.
       PROCEDURE DIVISION.
           MOVE FUNCTION NUMVAL("12.5") TO ED
           DISPLAY "[" ED "]"
           COMPUTE N = FUNCTION MAX(1.5 2.5) * 2
           DISPLAY N
           STOP RUN.
