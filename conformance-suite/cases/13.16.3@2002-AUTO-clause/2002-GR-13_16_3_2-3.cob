      *>--- conformance-case
      *> id: 2002-GR-13_16_3_2-3
      *> rules: [2002-GR-13.16.3.2-3]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.3.2 GR3 (AUTO clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR3: AUTO 'takes effect during the execution of an ACCEPT
      *> screen statement'; the test runs no ACCEPT and DISPLAYs
      *> unedited numeric WS-CODE; what the text leaves to the
      *> implementor, which this test does not show: B.3: 'the screen
      *> section, the screen format of the ACCEPT statement ... are
      *> dependent on the functionality of the processor'. Whether
      *> screens exist, and how AUTO moves the cursor, is the
      *> processor's (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AUTOTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE SPACES.
       01 WS-CODE PIC 9(3) VALUE ZERO.
       01 WS-CODE-E PIC ZZ9.
       SCREEN SECTION.
       01 SCR-ENTRY.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(5) USING WS-NAME AUTO.
          05 LINE 2 COLUMN 7 PIC 9(3) USING WS-CODE AUTO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO WS-NAME
           MOVE 123 TO WS-CODE
           MOVE WS-CODE TO WS-CODE-E
           DISPLAY "NAME=" WS-NAME
           DISPLAY "CODE=" WS-CODE-E
           IF WS-NAME = "ABCDE" AND WS-CODE = 123
              DISPLAY "AUTO INERT WITHOUT ACCEPT"
           ELSE
              DISPLAY "DATA ALTERED"
           END-IF
           STOP RUN.
