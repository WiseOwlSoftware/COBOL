      *>--- conformance-case
      *> id: 2002-SR-8_7_5_2-2
      *> rules: [2002-SR-8.7.5.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.5.2 SR2 (Relational operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       01 B PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           IF A IS GREATER THAN OR EQUAL TO 3 DISPLAY "GE" END-IF
           IF A IS NOT > B DISPLAY "NG" END-IF
           IF B IS NOT < A DISPLAY "NL" END-IF
           IF A <= B DISPLAY "LE" END-IF
           IF A IS NOT = B DISPLAY "NE" END-IF
           IF A IS EQUAL TO 3 DISPLAY "EQ" END-IF
           STOP RUN.
