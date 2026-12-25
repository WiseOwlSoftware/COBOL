      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_6_2-p2
      *> rules: [2002-GR-8.8.4.1.1.6.2-p2, 2002-GR-8.8.4.1.1.6.2-p1,
      *>    2014-GR-8.8.4.1.1.6.2-p1]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.6.2 p2 (Comparison of alphanumeric operands).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS LOC-SEQ.
       SPECIAL-NAMES.
           ALPHABET LOC-SEQ FOR ALPHANUMERIC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X(4) VALUE "ABC".
       01 B1 PIC A(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF B1 = A1
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT-EQUAL"
           END-IF
           STOP RUN.
