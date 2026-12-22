      *>--- conformance-case
      *> id: SR-12_3_6_3-1
      *> rules: [SR-12.3.6.3-1, 2014-FMT-12.3.6.1, 2014-SR-12.3.5.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.3.6.3 SR1 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLLSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS BA-ORDER.
       SPECIAL-NAMES.
           ALPHABET BA-ORDER FOR ALPHANUMERIC IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "A".
       01 WS-B PIC X VALUE "B".
       PROCEDURE DIVISION.
           IF WS-B < WS-A
               DISPLAY "B BEFORE A"
           ELSE
               DISPLAY "A BEFORE B"
           END-IF
           IF WS-A < WS-B
               DISPLAY "WRONG"
           ELSE
               DISPLAY "A NOT LESS"
           END-IF
           STOP RUN.
