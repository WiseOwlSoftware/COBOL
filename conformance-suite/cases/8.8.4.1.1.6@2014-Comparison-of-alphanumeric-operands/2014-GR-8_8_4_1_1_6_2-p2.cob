      *>--- conformance-case
      *> id: 2014-GR-8_8_4_1_1_6_2-p2
      *> rules: [2014-GR-8.8.4.1.1.6.2-p2]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1.6.2 p2 (Comparison of alphanumeric operands).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCALPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LA.
       SPECIAL-NAMES.
           ALPHABET LA IS LOCALE ES
           LOCALE ES IS "es-ES".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC A VALUE "a".
       01 A2 PIC A VALUE "B".
       01 X2 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A1 < A2 DISPLAY "A-A LOC" ELSE DISPLAY "A-A NAT".
           IF A1 < X2 DISPLAY "A-X LOC" ELSE DISPLAY "A-X NAT".
           STOP RUN.
