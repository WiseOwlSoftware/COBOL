      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_8_1-1
      *> rules: [2002-GR-8.8.4.1.1.8.1-1, 2014-GR-8.8.4.1.1.8-p2,
      *>    2014-GR-8.8.4.1.1.8.1-1, 2014-GR-12.3.6.3-7,
      *>    2002-GR-12.2.6.3-7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.8.1 GR1 (Comparison of national operands). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE
               FOR NATIONAL IS UCS.
       SPECIAL-NAMES.
           ALPHABET UCS FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1 PIC N(2) VALUE N"AZ".
       01 X2 PIC N(2) VALUE N"BA".
       01 X3 PIC N(2) VALUE N"AZ".
       01 Y1 PIC N(1) VALUE N"A".
       01 Y2 PIC N(1) VALUE N"B".
       PROCEDURE DIVISION.
           IF X1 = X3
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF X1 = X2
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           IF X1 < X2 AND Y1 < Y2
               DISPLAY "FIRST PAIR DECIDES"
           ELSE
               DISPLAY "WRONG"
           END-IF
           STOP RUN.
