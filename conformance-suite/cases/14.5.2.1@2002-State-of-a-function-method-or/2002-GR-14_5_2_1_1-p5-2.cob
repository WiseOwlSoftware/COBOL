      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_1-p5-2
      *> rules: [2002-GR-14.5.2.1.1-p5, 2014-GR-14.6.2.1.1-p5,
      *>    GR-14.6.2.2-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.1.1 p5 (State of a function, method, or program).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Each program compares by its own collating sequence, at its
      *> first activation and after the other one ran: SUBC orders B
      *> before A, MAINP A before B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       01 B PIC X VALUE "B".
       PROCEDURE DIVISION.
           CALL "SUBC"
           IF A < B DISPLAY "MAIN ISO" ELSE DISPLAY "MAIN REV" END-IF
           CALL "SUBC"
           IF A < B DISPLAY "MAIN ISO" ELSE DISPLAY "MAIN REV" END-IF
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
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
