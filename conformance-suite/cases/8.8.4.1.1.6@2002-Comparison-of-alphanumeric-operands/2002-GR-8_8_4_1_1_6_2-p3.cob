      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_6_2-p3
      *> rules: [2002-GR-8.8.4.1.1.6.2-p3, 2014-GR-8.8.4.1.1.6.2-p3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.6.2 p3 (Comparison of alphanumeric operands).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Two zero-length operands are equal. The program
      *> names its own computer-name MY-COMPUTER, which breaks the
      *> portability rule; it must write SUITE-COMPUTER; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCZERO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LOC-ALPHA.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR ALPHANUMERIC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 G1.
          05 T1 PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01 G2.
          05 T2 PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF G1 = G2
               DISPLAY "ZERO EQUAL"
           ELSE
               DISPLAY "ZERO NOT EQUAL"
           END-IF
           STOP RUN.
