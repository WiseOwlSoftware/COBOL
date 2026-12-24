      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_35-2
      *> rules: [2002-SR-8.10-T1.35, 2014-SR-8.10-T1.47]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 35 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.10 Table 1 row 35: NONE is a keyword in the DEFAULT clause
      *> and a user-defined word elsewhere. §2002:13.16.16.3 GR1: DEFAULT NONE
      *> leaves the item unchanged by VALIDATE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D35.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NONE PIC X(4) VALUE "ABCD".
       01 G.
          05 A PIC 99 DEFAULT IS NONE.
          05 B PIC 99 DEFAULT IS 7.
       PROCEDURE DIVISION.
           DISPLAY NONE
           MOVE 5 TO A
           MOVE 6 TO B
           DISPLAY A B
           STOP RUN.
