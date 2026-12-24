      *>--- conformance-case
      *> id: 2002-GR-14_8_10-p2
      *> rules: [2002-GR-14.8.10-p2]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10 p2 (Statements). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: DISPLAY
      *> screen statement causes data ... to be displayed on the
      *> terminal screen with specified attributes and at the specified
      *> position; what the text leaves to the implementor, which this
      *> test does not show: B.3: 'the screen section, ... and the
      *> screen format of the DISPLAY statement are dependent on the
      *> functionality of the processor.' What reaches the terminal, and
      *> whether DISPLAY SCR writes to standard output at all, is left
      *> open (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRDSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5) VALUE "HELLO".
       01  WS-FLAG PIC X VALUE "N".
       01  RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01  SCR.
           05  LINE 1 COLUMN 1 VALUE "NAME:".
           05  LINE 1 COLUMN 7 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               DISPLAY SCR
           END-IF
           DISPLAY RESULT-GAP
           DISPLAY WS-NAME
           DISPLAY RESULT-GAP
           DISPLAY "DONE"
           STOP RUN.
