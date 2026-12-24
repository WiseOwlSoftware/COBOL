      *>--- conformance-case
      *> id: 2002-GR-13_16_21_3-1
      *> rules: [2002-GR-13.16.21.3-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.21.3 GR1 (FOREGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: when a DISPLAY screen statement referencing
      *> the screen item is executed, the content of identifier-1 shall
      *> be in the range 0 to 7; GR2: it is the color number used for
      *> display; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 1: the screen section and screen
      *> DISPLAY 'are dependent on the functionality of the processor'.
      *> How a colored screen item reaches the device (escape codes,
      *> 'HELLO' on line 1) is left open. 14.9.11.4 GR1 also leaves the
      *> DISPLAY form of numeric FG-COLOR (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FGCOLR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FG-COLOR PIC 9 VALUE 0.
       01 FG-OUT PIC Z9.
       SCREEN SECTION.
       01 COLOR-SCREEN.
          05 LINE 1 COLUMN 1 VALUE "HELLO"
             FOREGROUND-COLOR IS FG-COLOR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 4 TO FG-COLOR
           MOVE FG-COLOR TO FG-OUT
           DISPLAY "FG=" FG-OUT
           IF FG-COLOR >= 0 AND FG-COLOR <= 7
               DISPLAY "FG IN RANGE"
           ELSE
               DISPLAY "FG OUT OF RANGE"
           END-IF
           STOP RUN.
