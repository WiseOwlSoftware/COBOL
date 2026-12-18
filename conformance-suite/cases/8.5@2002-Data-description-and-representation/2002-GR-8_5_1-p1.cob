      *>--- conformance-case
      *> id: 2002-GR-8_5_1-p1
      *> rules: [2002-GR-8.5.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1 p1 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Does 8.5.1 p1 by itself require any
      *> observable program behavior, or only implementor documentation?
      *> The draft's 1235/EQUAL follows from the MOVE, ADD and numeric
      *> comparison rules, not from it. Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D-ITEM  PIC 9(4) VALUE 1234.
       01  B-ITEM  PIC 9(4) USAGE BINARY.
       01  P-ITEM  PIC 9(4) USAGE PACKED-DECIMAL.
       01  R-ITEM  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE D-ITEM TO B-ITEM
           MOVE B-ITEM TO P-ITEM
           ADD 1 TO P-ITEM
           MOVE P-ITEM TO R-ITEM
           DISPLAY R-ITEM
           IF B-ITEM = D-ITEM
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
