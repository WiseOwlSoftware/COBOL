      *>--- conformance-case
      *> id: 2002-SR-12_3_4_6_2-1
      *> rules: [2002-SR-12.3.4.6.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.6.2 SR1 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV-ALPHA.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA IS "Z" "Y" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X VALUE "A".
       01  WS-Y PIC X VALUE "Y".
       01  WS-Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-Z < WS-A
               DISPLAY "Z<A"
           ELSE
               DISPLAY "Z>=A"
           END-IF
           IF WS-Y < WS-A
               DISPLAY "Y<A"
           ELSE
               DISPLAY "Y>=A"
           END-IF
           IF WS-Z < WS-Y
               DISPLAY "Z<Y"
           ELSE
               DISPLAY "Z>=Y"
           END-IF
           STOP RUN.
