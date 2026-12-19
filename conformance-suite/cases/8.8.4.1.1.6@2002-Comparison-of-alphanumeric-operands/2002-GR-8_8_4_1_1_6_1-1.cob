      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_6_1-1
      *> rules: [2002-GR-8.8.4.1.1.6.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.6.1 GR1 (Comparison of alphanumeric operands).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Portability: the program names its own
      *> computer-name MYCOMPUTER in OBJECT-COMPUTER; a portable test
      *> writes SUITE-COMPUTER. Expected lines are right under
      *> STANDARD-1; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPALN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASCII-SEQ.
       SPECIAL-NAMES.
           ALPHABET ASCII-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(3) VALUE "AZZ".
       01 W-B PIC X(3) VALUE "BAA".
       01 W-C PIC X(3) VALUE "AZZ".
       01 W-D PIC X(3) VALUE "ABD".
       01 W-E PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W-A < W-B
               DISPLAY "AZZ LESS THAN BAA"
           ELSE
               DISPLAY "AZZ NOT LESS THAN BAA"
           END-IF
           IF W-A = W-C
               DISPLAY "AZZ EQUAL AZZ"
           ELSE
               DISPLAY "AZZ NOT EQUAL AZZ"
           END-IF
           IF W-D > W-E
               DISPLAY "ABD GREATER THAN ABC"
           ELSE
               DISPLAY "ABD NOT GREATER THAN ABC"
           END-IF
           IF W-B > W-A
               DISPLAY "BAA GREATER THAN AZZ"
           ELSE
               DISPLAY "BAA NOT GREATER THAN AZZ"
           END-IF
           STOP RUN.
