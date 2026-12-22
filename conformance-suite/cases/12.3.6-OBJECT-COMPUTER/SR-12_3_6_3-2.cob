      *>--- conformance-case
      *> id: SR-12_3_6_3-2
      *> rules: [SR-12.3.6.3-2, GR-8.8.4.2.9-p1, 2014-SR-12.3.5.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.6.3 SR2 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCOLL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. MY-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS REV-NAT.
       SPECIAL-NAMES.
           ALPHABET REV-NAT FOR NATIONAL IS N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NA PIC N VALUE N"A".
       01 NB PIC N VALUE N"B".
       01 NC PIC N VALUE N"C".
       PROCEDURE DIVISION.
           IF NA > NB
               DISPLAY "A AFTER B"
           ELSE
               DISPLAY "A NOT AFTER B"
           END-IF
           IF NC > NA
               DISPLAY "C AFTER A"
           ELSE
               DISPLAY "C NOT AFTER A"
           END-IF
           STOP RUN.
