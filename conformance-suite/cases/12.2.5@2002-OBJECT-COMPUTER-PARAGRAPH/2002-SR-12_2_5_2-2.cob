      *>--- conformance-case
      *> id: 2002-SR-12_2_5_2-2
      *> rules: [2002-SR-12.2.5.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.5.2 SR2 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. NATSEQ-MACHINE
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
