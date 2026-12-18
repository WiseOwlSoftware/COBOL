      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_2_1-p4
      *> rules: [2002-GR-14.5.2.1.2.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.2.1.2.1 p4 (Initial and last-used states of data).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV-ALPHA.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-B PIC X VALUE "B".
       01 W-A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W-B < W-A
               DISPLAY "B BEFORE A"
           ELSE
               DISPLAY "A BEFORE B"
           END-IF
           STOP RUN.
