      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_6-p1
      *> rules: [2002-GR-8.8.4.1.1.6-p1, 2014-GR-8.8.4.1.1.6-p1,
      *>    2014-GR-8.8.4.1.1.6-p2, 2002-GR-8.8.4.1.1.6.1-1,
      *>    2014-GR-8.8.4.1.1.6.1-1, 2002-GR-8.8.4.1.1.6-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.6 p1 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS ALT.
       SPECIAL-NAMES.
           ALPHABET ALT IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X VALUE "A".
       01 B1 PIC X VALUE "B".
       01 Z1 PIC X VALUE "0".
       PROCEDURE DIVISION.
           IF A1 > B1
               DISPLAY "A AFTER B"
           ELSE
               DISPLAY "A NOT AFTER B"
           END-IF
           IF B1 < Z1
               DISPLAY "B BEFORE ZERO"
           ELSE
               DISPLAY "B NOT BEFORE ZERO"
           END-IF
           STOP RUN.
