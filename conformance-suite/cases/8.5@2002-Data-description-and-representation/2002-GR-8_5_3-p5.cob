      *>--- conformance-case
      *> id: 2002-GR-8_5_3-p5
      *> rules: [2002-GR-8.5.3-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 p5 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PAIR-T TYPEDEF STRONG.
          05 PART-A PIC X(3).
          05 PART-B PIC 9(2).
       01 SRC TYPE PAIR-T.
       01 DST TYPE PAIR-T.
       01  PART-B-E1 PIC Z9.
       PROCEDURE DIVISION.
           MOVE "ABC" TO PART-A OF SRC
           MOVE 42 TO PART-B OF SRC
           MOVE SRC TO DST
           DISPLAY PART-A OF DST
           MOVE PART-B OF DST TO PART-B-E1
           DISPLAY PART-B-E1
           STOP RUN.
