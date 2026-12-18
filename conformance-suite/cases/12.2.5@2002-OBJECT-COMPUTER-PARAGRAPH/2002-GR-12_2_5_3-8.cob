      *>--- conformance-case
      *> id: 2002-GR-12_2_5_3-8
      *> rules: [2002-GR-12.2.5.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.5.3 GR8 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCLS2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
           IF W IS ALPHABETIC-LOWER
               DISPLAY "LOWER"
           ELSE
               DISPLAY "NOT LOWER"
           END-IF
           IF W IS ALPHABETIC-UPPER
               DISPLAY "UPPER"
           ELSE
               DISPLAY "NOT UPPER"
           END-IF
           STOP RUN.
