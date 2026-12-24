      *>--- conformance-case
      *> id: 2002-GR-9_2_5-p2
      *> rules: [2002-GR-9.2.5-p2]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:9.2.5 p2 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.2.5 p2:
      *> the cursor locator is set to the cursor position at the time
      *> the operator presses the terminator key; this needs a terminal
      *> and an operator; what the text leaves to the implementor, which
      *> this test does not show: B.3 item 1: the CURSOR and CRT STATUS
      *> clauses, the screen section and the screen ACCEPT/DISPLAY "are
      *> dependent on the functionality of the processor". Whether a
      *> screen ACCEPT can succeed in a batch run with no operator is
      *> left open (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS CURSOR-POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CURSOR-POS.
           03  CUR-LINE        PIC 9(3) VALUE 1.
           03  CUR-COL         PIC 9(3) VALUE 1.
       01  WS-IN               PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01  SCR.
           05  LINE 1 COLUMN 1 PIC X(5) USING WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "CURSOR CLAUSE ACCEPTED"
           STOP RUN.
