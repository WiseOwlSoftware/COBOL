      *>--- conformance-case
      *> id: 2002-SR-12_3_4_6_2-2
      *> rules: [2002-SR-12.3.4.6.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.6.2 SR2 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCOLL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. GENERIC-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ALNUM-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ALNUM-SEQ FOR ALPHANUMERIC IS NATIVE
           ALPHABET NAT-SEQ FOR NATIONAL IS N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NA PIC N VALUE N"A".
       01 NB PIC N VALUE N"B".
       01 NC PIC N VALUE N"C".
       PROCEDURE DIVISION.
       MAIN-PARA.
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
