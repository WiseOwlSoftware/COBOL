      *>--- conformance-case
      *> id: 2002-GR-9_2_3-2
      *> rules: [2002-GR-9.2.3-2]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:9.2.3 GR2 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: CRT
      *> status = 1xxx: termination achieved by the operator pressing a
      *> function key. The rule shows only through operator keystrokes
      *> during an ACCEPT screen statement; what the text leaves to the
      *> implementor, which this test does not show: B.3: 'The CURSOR
      *> and CRT STATUS clauses in the SPECIAL-NAMES paragraph, the
      *> screen section, the screen format of the ACCEPT statement...
      *> are dependent on the functionality of the processor';
      *> keystrokes need an operator (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTFKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT    PIC X(4) VALUE SPACES.
       01 WS-FLAG   PIC 9 VALUE 0.
       01 WS-NAME   PIC X(5) VALUE SPACES.
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) USING WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
              ACCEPT SCR
              IF WS-CRT (1:1) = "1"
                 DISPLAY RESULT-GAP
                 DISPLAY "FUNCTION KEY"
              END-IF
           END-IF
           DISPLAY RESULT-GAP
           DISPLAY "SCREEN OK"
           STOP RUN.
