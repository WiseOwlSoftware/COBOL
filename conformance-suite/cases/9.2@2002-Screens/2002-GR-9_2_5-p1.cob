      *>--- conformance-case
      *> id: 2002-GR-9_2_5-p1
      *> rules: [2002-GR-9.2.5-p1]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:9.2.5 p1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: Cursor
      *> locator is set by the runtime "during execution of an ACCEPT
      *> screen statement"; the test never executes ACCEPT, so its
      *> output does not depend on the rule; what the text leaves to the
      *> implementor, which this test does not show: B.3: "The CURSOR
      *> and CRT STATUS clauses in the SPECIAL-NAMES paragraph, the
      *> screen section, the screen format of the ACCEPT statement...are
      *> dependent on the functionality of the processor"; operator
      *> input is not portable (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS CURSOR-POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CURSOR-POS.
          05 CUR-LINE PIC 9(3).
          05 CUR-COL  PIC 9(3).
       01 ED-LINE PIC ZZ9.
       01 ED-COL  PIC ZZ9.
       01 WS-IN   PIC X(5) VALUE SPACES.
       01 WS-FLAG PIC X VALUE "N".
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) USING WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO CUR-LINE
           MOVE 1 TO CUR-COL
           IF WS-FLAG = "Y"
              ACCEPT SCR
           END-IF
           MOVE CUR-LINE TO ED-LINE
           MOVE CUR-COL TO ED-COL
           DISPLAY RESULT-GAP
           DISPLAY ED-LINE
           DISPLAY RESULT-GAP
           DISPLAY ED-COL
           STOP RUN.
