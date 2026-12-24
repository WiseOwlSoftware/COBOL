      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_6-p2
      *> rules: [2002-GR-8.8.4.1.1.6-p2, 2002-GR-8.8.4.1.1.6.2-p1,
      *>    2014-GR-8.8.4.1.1.6-p2, 2014-GR-8.8.4.1.1.6.2-p1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.6 p2; §2002:8.8.4.1.1.6.2 p1 (Relation
      *> conditions). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by
      *> inventory-2002 pilot by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTRUNC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LOC-SEQ.
       SPECIAL-NAMES.
           ALPHABET LOC-SEQ FOR ALPHANUMERIC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 G-EMPTY.
          05 T1 PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01 SP3 PIC X(3) VALUE SPACES.
       01 SP1 PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SP3 = SP1
               DISPLAY "SPACES EQUAL"
           ELSE
               DISPLAY "SPACES NOT EQUAL"
           END-IF
           IF G-EMPTY = SP3
               DISPLAY "EMPTY EQUAL SPACES"
           ELSE
               DISPLAY "EMPTY NOT EQUAL SPACES"
           END-IF
           IF G-EMPTY < SP3
               DISPLAY "EMPTY LESS"
           ELSE
               DISPLAY "EMPTY NOT LESS"
           END-IF
           STOP RUN.
