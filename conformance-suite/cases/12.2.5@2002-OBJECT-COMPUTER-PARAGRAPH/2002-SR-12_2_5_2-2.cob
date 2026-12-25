      *>--- conformance-case
      *> id: 2002-SR-12_2_5_2-2
      *> rules: [2002-SR-12.2.5.2-2, 2014-SR-12.3.5.2-2,
      *>    SR-12.3.6.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.2 SR2 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> program names its own computer-name NATSEQ-MACHINE, which
      *> breaks the portability rule. 8.3.1.1.2: computer-name formation
      *> is the implementor's. Expected lines are otherwise right; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The control of 2014-SR-12_3_5_2-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NAT-ALPHA.
       SPECIAL-NAMES.
           ALPHABET NAT-ALPHA FOR NATIONAL IS N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N-A PIC N USAGE NATIONAL VALUE N"A".
       01  N-B PIC N USAGE NATIONAL VALUE N"B".
       PROCEDURE DIVISION.
           IF N-B < N-A
               DISPLAY "B BEFORE A"
           ELSE
               DISPLAY "A BEFORE B"
           END-IF
           IF N-A > N-B
               DISPLAY "A AFTER B"
           ELSE
               DISPLAY "A NOT AFTER B"
           END-IF
           STOP RUN.
