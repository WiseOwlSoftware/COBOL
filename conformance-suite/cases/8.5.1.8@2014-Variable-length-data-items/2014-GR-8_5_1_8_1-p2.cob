      *>--- conformance-case
      *> id: 2014-GR-8_5_1_8_1-p2
      *> rules: [2014-GR-8.5.1.8.1-p2, GR-8.5.1.11.2-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.11.2 p2: variable-length items, "however they might
      *> change during execution, do not in any way affect the addresses
      *> of their neighbors". The table T grows to 50 occurrences
      *> between A and B; the addresses of A and B stay, and L, based on
      *> the old address of B, shows the new content of B.
      *> §2014:8.5.1.8.1 p2 (Variable-length data items). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADR3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(3) VALUE "PFX".
          05 T PIC X(3) OCCURS DYNAMIC CAPACITY IN TC FROM 1.
          05 B PIC X(3) VALUE "SFX".
       01 PA1 USAGE POINTER.
       01 PB1 USAGE POINTER.
       01 PA2 USAGE POINTER.
       01 PB2 USAGE POINTER.
       01 L PIC X(3) BASED.
       PROCEDURE DIVISION.
       MAIN.
           SET PA1 TO ADDRESS OF A
           SET PB1 TO ADDRESS OF B
           MOVE "zzz" TO T(50)
           SET PA2 TO ADDRESS OF A
           SET PB2 TO ADDRESS OF B
           IF PA1 = PA2 DISPLAY "A SAME" ELSE DISPLAY "A MOVED" END-IF
           IF PB1 = PB2 DISPLAY "B SAME" ELSE DISPLAY "B MOVED" END-IF
           SET ADDRESS OF L TO PB1
           MOVE "NEW" TO B
           DISPLAY "L=" L
           STOP RUN.
