      *>--- conformance-case
      *> id: 2002-GR-8_1_4-p1
      *> rules: [2002-GR-8.1.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.4 p1 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV-ALPHA.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1 PIC X USAGE DISPLAY VALUE "A".
       01 X2 PIC X USAGE DISPLAY VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X1 > X2
               DISPLAY "A AFTER B"
           ELSE
               DISPLAY "A NOT AFTER B"
           END-IF
           STOP RUN.
