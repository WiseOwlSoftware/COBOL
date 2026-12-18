      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2_2-p1
      *> rules: [2002-GR-8.3.1.1.2.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2.2 p1 (System-names). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Which code-names must an implementation accept (e.g.
      *> in the ALPHABET clause), and what code set and collating
      *> sequence does each identify, so that a portable program could
      *> observe the effect? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODENAME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS ASC.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-LOW   PIC X VALUE "a".
       01 W-UP    PIC X VALUE "B".
       01 W-DIG   PIC X VALUE "1".
       PROCEDURE DIVISION.
           IF W-LOW > W-UP
               DISPLAY "LOWER-A AFTER UPPER-B"
           ELSE
               DISPLAY "LOWER-A NOT AFTER UPPER-B"
           END-IF
           IF W-DIG < W-UP
               DISPLAY "DIGIT BEFORE LETTER"
           ELSE
               DISPLAY "DIGIT NOT BEFORE LETTER"
           END-IF
           STOP RUN.
