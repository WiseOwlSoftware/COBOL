      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_8_2-p1
      *> rules: [2002-GR-8.8.4.1.1.8.2-p1, 2014-GR-8.8.4.1.1.8.2-p1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.8.2 p1 (Comparison of national operands). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS LOC-ALPHA.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR NATIONAL IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC N(2) VALUE N"AB".
       01 B PIC N(5) VALUE N"AB".
       01 C PIC N(3) VALUE SPACES.
       PROCEDURE DIVISION.
           IF A = B
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL"
           END-IF
           IF C = N" "
               DISPLAY "SPACES EQUAL"
           ELSE
               DISPLAY "SPACES UNEQUAL"
           END-IF
           STOP RUN.
