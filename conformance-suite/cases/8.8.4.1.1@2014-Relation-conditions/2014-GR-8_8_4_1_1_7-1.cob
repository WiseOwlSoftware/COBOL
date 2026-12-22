      *>--- conformance-case
      *> id: 2014-GR-8_8_4_1_1_7-1
      *> rules: [2014-GR-8.8.4.1.1.7-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1.7 GR1 (Relation conditions). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  G1 GROUP-USAGE BIT.
           05  T1 PIC 1 OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01  G2 GROUP-USAGE BIT.
           05  T2 PIC 1 OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF G1 = G2
               DISPLAY "ZL-EQ T"
           ELSE
               DISPLAY "ZL-EQ F"
           END-IF
           IF G1 NOT = G2
               DISPLAY "ZL-NE T"
           ELSE
               DISPLAY "ZL-NE F"
           END-IF
           GOBACK.
       END PROGRAM D07.
