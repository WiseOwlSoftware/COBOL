      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_2_1-L2_3
      *> rules: [2002-GR-14.5.2.1.2.1-L2.3]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.1.2.1 GRL2.3 (Initial and last-used states of
      *> data). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the review
      *> pass of the suite-2002 stage 1 (kb/Work PB7257), its verdict on
      *> the earlier test IMPLEMENTOR: GRL2.3: attributes of screen
      *> items are set as specified in the screen description entry; the
      *> test DISPLAYs unedited numeric WS-NUM, which breaks the
      *> portability rule; what the text leaves to the implementor,
      *> which this test does not show: B.3 item 1: 'the screen section
      *> ... and the screen format of the DISPLAY statement are
      *> dependent on the functionality of the processor'. Attribute
      *> rendition is left to the terminal (item 2); none of it shows
      *> through DISPLAY (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRATTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ABCDE".
       01 WS-NUM  PIC 9(3) VALUE 42.
       01 WS-ED   PIC ZZ9.
       SCREEN SECTION.
       01 S-MAIN.
           05 LINE 1 COLUMN 1 VALUE "NAME:" HIGHLIGHT.
           05 S-NAME LINE 1 COLUMN 7 PIC X(5) USING WS-NAME
              REVERSE-VIDEO.
           05 LINE 2 COLUMN 1 VALUE "NUM:" UNDERLINE.
           05 S-NUM LINE 2 COLUMN 7 PIC ZZ9 FROM WS-NUM
              BLINK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-NAME
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           DISPLAY "DONE"
           STOP RUN.
