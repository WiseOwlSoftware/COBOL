      *>--- conformance-case
      *> id: 2002-GR-9_2_4-p3
      *> rules: [2002-GR-9.2.4-p3]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:9.2.4 p3 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> How can a conforming program observe, through any defined
      *> result, whether the cursor was visible and placed where
      *> keyboard input appears during an ACCEPT screen statement?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURSVIS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC 9 VALUE 0.
       01 WS-NAME PIC X(10) VALUE SPACES.
       01 RESULT-LINE PIC X(60).
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 NAME-SCREEN.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(10) USING WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               ACCEPT NAME-SCREEN
           END-IF
           MOVE SPACES TO RESULT-LINE
           STRING "NAME=[" WS-NAME "]" DELIMITED BY SIZE
               INTO RESULT-LINE
           DISPLAY RESULT-GAP
           DISPLAY RESULT-LINE
           STOP RUN.
