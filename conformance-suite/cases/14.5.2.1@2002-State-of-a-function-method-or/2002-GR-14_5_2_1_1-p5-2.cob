      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_1-p5-2
      *> rules: [2002-GR-14.5.2.1.1-p5, 2014-GR-14.6.2.1.1-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.2.1.1 p5 (State of a function, method, or program).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       01 B PIC X VALUE "B".
       PROCEDURE DIVISION.
           CALL "SUBC"
           IF A < B DISPLAY "MAIN NATIVE" ELSE DISPLAY "MAIN REV" END-IF
           CALL "SUBC"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       01 B PIC X VALUE "B".
       PROCEDURE DIVISION.
           IF A > B DISPLAY "SUB REV" ELSE DISPLAY "SUB NATIVE" END-IF
           GOBACK.
       END PROGRAM SUBC.
