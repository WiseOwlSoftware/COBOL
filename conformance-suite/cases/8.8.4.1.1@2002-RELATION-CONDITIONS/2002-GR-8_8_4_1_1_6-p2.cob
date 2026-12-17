      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_6-p2
      *> rules: [2002-GR-8.8.4.1.1.6-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.6 p2 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV-ALPHA.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA IS "Z" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "A".
       01 WS-B PIC X VALUE "Z".
       PROCEDURE DIVISION.
           IF WS-B < WS-A
               DISPLAY "Z-FIRST"
           ELSE
               DISPLAY "A-FIRST"
           END-IF
           STOP RUN.
