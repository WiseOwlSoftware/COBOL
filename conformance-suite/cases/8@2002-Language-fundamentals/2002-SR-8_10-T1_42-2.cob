      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_42-2
      *> rules: [2002-SR-8.10-T1.42, 2014-SR-8.10-T1.56]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 42 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.10 Table 1 row 42: RELATION is a keyword in the
      *> VALIDATE-STATUS clause (13.16.60) and a user-defined word elsewhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D42.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RELATION PIC X(5) VALUE "HELLO".
       01 G.
          05 A PIC 9 VALUE 5.
          05 B PIC 9 VALUE 5.
       01 S1 PIC X VALUE SPACE
          VALIDATE-STATUS IS "R" WHEN ERROR ON RELATION FOR B.
       PROCEDURE DIVISION.
           VALIDATE G
           DISPLAY RELATION
           STOP RUN.
