      *>--- conformance-case
      *> id: 2002-GR-14_8_1-p2
      *> rules: [2002-GR-14.8.1-p2]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:14.8.1 p2 (Statements). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: ACCEPT
      *> screen: the operator is given the opportunity to modify the
      *> input items; inconsistent data: the implementation may prompt
      *> the operator or set an exception condition; what the text
      *> leaves to the implementor, which this test does not show: B.3
      *> item 1: the screen section and the screen ACCEPT/DISPLAY 'are
      *> dependent on the functionality of the processor'. The run needs
      *> a terminal and an operator, and the reaction to bad input is
      *> the implementation's. Only acceptance of the form is portable
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCSCR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS WS-CUR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(10) VALUE "INITIAL".
       01 WS-CUR  PIC 9(4) VALUE 0.
       01 WS-CUR-E PIC Z(3)9.
       01 WS-FLAG PIC 9 VALUE 0.
       01 RESULT-LINE PIC X(60).
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(10) USING WS-NAME.
       PROCEDURE DIVISION.
           IF WS-FLAG = 1
               ACCEPT SCR
                   ON EXCEPTION
                       DISPLAY RESULT-GAP
                       DISPLAY "EXC"
                   NOT ON EXCEPTION
                       DISPLAY RESULT-GAP
                       DISPLAY "OK"
               END-ACCEPT
           END-IF
           MOVE WS-CUR TO WS-CUR-E
           MOVE SPACES TO RESULT-LINE
           STRING "NAME=" WS-NAME "." DELIMITED BY SIZE
               INTO RESULT-LINE
           DISPLAY RESULT-GAP
           DISPLAY RESULT-LINE
           MOVE SPACES TO RESULT-LINE
           STRING "CUR=" WS-CUR-E DELIMITED BY SIZE
               INTO RESULT-LINE
           DISPLAY RESULT-GAP
           DISPLAY RESULT-LINE
           DISPLAY RESULT-GAP
           DISPLAY "DONE"
           STOP RUN.
