      *>--- conformance-case
      *> id: SR-12_4_5_7_3-1
      *> rules: [SR-12.4.5.7.3-1, 2014-SR-12.4.4.6.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.7.3 SR1 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. DUMMY
           PROGRAM COLLATING SEQUENCE IS REV-ALPHA.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA FOR ALPHANUMERIC IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "A".
       01 WS-B PIC X VALUE "B".
       01 WS-C PIC X VALUE "C".
       PROCEDURE DIVISION.
           IF WS-A > WS-B
               DISPLAY "A AFTER B"
           ELSE
               DISPLAY "A NOT AFTER B"
           END-IF
           IF WS-C > WS-A
               DISPLAY "C AFTER A"
           ELSE
               DISPLAY "C NOT AFTER A"
           END-IF
           STOP RUN.
