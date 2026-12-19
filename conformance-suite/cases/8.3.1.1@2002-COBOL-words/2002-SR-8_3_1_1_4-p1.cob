      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_4-p1
      *> rules: [2002-SR-8.3.1.1.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.4 p1 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CYCLE PIC 9 VALUE 3.
       01  CYCLE-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CYCLE
           MOVE CYCLE TO CYCLE-E
           DISPLAY CYCLE-E
           STOP RUN.
