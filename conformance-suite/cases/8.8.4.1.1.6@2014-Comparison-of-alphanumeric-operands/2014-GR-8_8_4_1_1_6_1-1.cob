      *>--- conformance-case
      *> id: 2014-GR-8_8_4_1_1_6_1-1
      *> rules: [2014-GR-8.8.4.1.1.6.1-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1.6.1 GR1 (Comparison of alphanumeric operands).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  G1.
           05  T1 PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01  G2.
           05  T2 PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF G1 = G2
               DISPLAY "ZL-EQ T"
           ELSE
               DISPLAY "ZL-EQ F"
           END-IF
           IF G1 < G2
               DISPLAY "ZL-LT T"
           ELSE
               DISPLAY "ZL-LT F"
           END-IF
           GOBACK.
       END PROGRAM D06.
