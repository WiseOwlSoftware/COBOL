      *>--- conformance-case
      *> id: SR-12_3_7_3-13
      *> rules: [SR-12.3.7.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.7.3 SR13 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHIMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS MY-SEQ.
       SPECIAL-NAMES.
           ALPHABET MY-SEQ IS "Z" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-Z PIC X VALUE "Z".
       01 W-A PIC X VALUE "A".
       01 W-B PIC X VALUE "B".
       PROCEDURE DIVISION.
           IF W-Z < W-A
               DISPLAY "Z BEFORE A"
           ELSE
               DISPLAY "A BEFORE Z"
           END-IF
           IF W-A < W-B
               DISPLAY "A BEFORE B"
           ELSE
               DISPLAY "B BEFORE A"
           END-IF
           IF W-Z < W-B
               DISPLAY "Z BEFORE B"
           ELSE
               DISPLAY "B BEFORE Z"
           END-IF
           STOP RUN.
