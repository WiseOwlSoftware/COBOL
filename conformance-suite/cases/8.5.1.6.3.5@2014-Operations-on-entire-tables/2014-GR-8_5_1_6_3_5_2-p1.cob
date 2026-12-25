      *>--- conformance-case
      *> id: 2014-GR-8_5_1_6_3_5_2-p1
      *> rules: [2014-GR-8.5.1.6.3.5.2-p1,
      *>    2014-GR-8.5.1.6.3.5.1-p1]
      *> accept: [2014]
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:8.5.1.6.3.5.2 p1 (Operations on entire tables). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1.
          05 DT PIC X OCCURS DYNAMIC CAPACITY IN DC.
       01 E1.
          05 ET PIC X OCCURS DYNAMIC CAPACITY IN CE.
       01 F1.
          05 FT PIC X OCCURS 3.
       01 N PIC 9.
       01 K PIC 9.
       01 O1.
          05 OT PIC X OCCURS 1 TO 4 DEPENDING ON N.
       01  K-E PIC X.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "A" TO DT(1) MOVE "B" TO DT(2)
           MOVE "A" TO ET(1) MOVE "B" TO ET(2) MOVE " " TO ET(3)
           IF D1 = E1 DISPLAY "DD EQ" ELSE DISPLAY "DD NE" END-IF
           MOVE "C" TO ET(3)
           IF D1 < E1 DISPLAY "DD LT" ELSE DISPLAY "DD GE" END-IF
           MOVE 2 TO N
           MOVE "A" TO OT(1) MOVE "B" TO OT(2)
           IF D1 = O1 DISPLAY "DO EQ" ELSE DISPLAY "DO NE" END-IF
           MOVE 3 TO N
           MOVE "Z" TO OT(3)
           IF D1 = O1 DISPLAY "DO EQ" ELSE DISPLAY "DO NE" END-IF
           MOVE "A" TO FT(1) MOVE "B" TO FT(2) MOVE " " TO FT(3)
           IF F1 = D1 DISPLAY "FD EQ" ELSE DISPLAY "FD NE" END-IF
           MOVE 2 TO N
           MOVE O1 TO E1
           MOVE CE TO K
           MOVE K TO K-E
           DISPLAY "E " K-E " " ET(1) ET(2)
           MOVE 3 TO N
           MOVE D1 TO O1
           MOVE N TO N-E
           DISPLAY "O [" OT(1) OT(2) OT(3) "] N=" N-E
           MOVE F1 TO E1
           MOVE CE TO K
           MOVE K TO K-E
           DISPLAY "E " K-E " [" ET(1) ET(2) ET(3) "]"
           STOP RUN.
