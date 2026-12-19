      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p1
      *> rules: [2002-GR-8.1.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 p1 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WEAK: 8.1.1
      *> p1: the computer's coded character set is the set of characters
      *> used in the memory of the computer during compilation or during
      *> execution; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-UP PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       01 WS-LO PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
       01 WS-DG PIC X(10) VALUE "0123456789".
       01 WS-SP PIC X(19) VALUE "+-*/=$,;. ""'()><&:_".
       01 WS-C26 PIC X(26) VALUE SPACES.
       01 WS-C19 PIC X(19) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE WS-UP TO WS-C26
           DISPLAY WS-C26
           MOVE WS-LO TO WS-C26
           DISPLAY WS-C26
           DISPLAY WS-DG
           MOVE WS-SP TO WS-C19
           DISPLAY WS-C19
           IF WS-C19 = "+-*/=$,;. ""'()><&:_"
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
