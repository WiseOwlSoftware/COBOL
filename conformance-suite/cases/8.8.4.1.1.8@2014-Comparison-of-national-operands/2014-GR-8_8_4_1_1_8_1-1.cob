      *>--- conformance-case
      *> id: 2014-GR-8_8_4_1_1_8_1-1
      *> rules: [2014-GR-8.8.4.1.1.8.1-1]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.1.8.1 GR1 (Comparison of national operands). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D08.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE SUITE-NATIONAL.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1
           ALPHABET SUITE-NATIONAL FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  G1 GROUP-USAGE NATIONAL.
           05  T1 PIC N OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01  G2 GROUP-USAGE NATIONAL.
           05  T2 PIC N OCCURS 0 TO 5 TIMES DEPENDING ON N.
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
       END PROGRAM D08.
