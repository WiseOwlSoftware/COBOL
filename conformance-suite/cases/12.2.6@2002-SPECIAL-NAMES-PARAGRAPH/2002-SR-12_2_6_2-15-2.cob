      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-15-2
      *> rules: [2002-SR-12.2.6.2-15]
      *> accept: [2002]
      *> requires: [A.1-184-ebcdic]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR15 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODENM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. PROGRAM COLLATING SEQUENCE IS A-EBC.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LOW-A  PIC X VALUE "a".
       01 UP-A   PIC X VALUE "A".
       01 DIG-0  PIC X VALUE "0".
       PROCEDURE DIVISION.
           IF LOW-A < UP-A DISPLAY "a-LT-A=Y" ELSE DISPLAY "a-LT-A=N"
           END-IF
           IF UP-A < DIG-0 DISPLAY "A-LT-0=Y" ELSE DISPLAY "A-LT-0=N"
           END-IF
           STOP RUN.
