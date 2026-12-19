      *>--- conformance-case
      *> id: 2002-SR-12_2_5_2-1
      *> rules: [2002-SR-12.2.5.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.5.2 SR1 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Computer-name MY-COMPUTER is implementor-formed (8.3.1.1.2);
      *> the suite requires SUITE-COMPUTER. Expected lines are right:
      *> MY-ALPHA orders Z,Y,X first; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS MY-ALPHA.
       SPECIAL-NAMES.
           ALPHABET MY-ALPHA FOR ALPHANUMERIC IS "Z" "Y" "X".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "A".
       01 WS-X PIC X VALUE "X".
       01 WS-Y PIC X VALUE "Y".
       01 WS-Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
           IF WS-Z < WS-A
               DISPLAY "Z BEFORE A"
           ELSE
               DISPLAY "A BEFORE Z"
           END-IF
           IF WS-Y < WS-X
               DISPLAY "Y BEFORE X"
           ELSE
               DISPLAY "X BEFORE Y"
           END-IF
           IF WS-Z < WS-Y
               DISPLAY "Z BEFORE Y"
           ELSE
               DISPLAY "Y BEFORE Z"
           END-IF
           STOP RUN.
