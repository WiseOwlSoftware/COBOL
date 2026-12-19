      *>--- conformance-case
      *> id: 2002-GR-14_5_2_2-p2
      *> rules: [2002-GR-14.5.2.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.2.2 p2 (State of a function, method, object, or
      *> program). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the review
      *> pass of the suite-2002 stage 1 (kb/Work PB7257), its verdict on
      *> the earlier test WRONG: Line 5 names its own computer-name
      *> MY-COMPUTER. A 2002 implementation may refuse a computer-name
      *> it does not define, so the program breaks the portability rule;
      *> it must write SUITE-COMPUTER; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLLSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS MYSEQ.
       SPECIAL-NAMES.
           ALPHABET MYSEQ IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X VALUE "A".
       01  WS-B PIC X VALUE "B".
       01  WS-C PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-A > WS-B
               DISPLAY "A AFTER B"
           ELSE
               DISPLAY "A NOT AFTER B"
           END-IF
           IF WS-C > WS-A
               DISPLAY "C AFTER A"
           ELSE
               DISPLAY "C NOT AFTER A"
           END-IF
           STOP RUN.
