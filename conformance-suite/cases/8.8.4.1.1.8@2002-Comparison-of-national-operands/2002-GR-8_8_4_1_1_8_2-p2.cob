      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_8_2-p2
      *> rules: [2002-GR-8.8.4.1.1.8.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.8.2 p2 (Comparison of national operands). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C1 PIC 9 VALUE 0.
       01 C2 PIC 9 VALUE 0.
       01 G1 GROUP-USAGE NATIONAL.
          05 E1 PIC N OCCURS 0 TO 5 DEPENDING ON C1.
       01 G2 GROUP-USAGE NATIONAL.
          05 E2 PIC N OCCURS 0 TO 5 DEPENDING ON C2.
       PROCEDURE DIVISION.
           IF G1 = G2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
