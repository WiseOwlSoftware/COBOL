      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_2_1-L2_3
      *> rules: [2002-GR-14.5.2.1.2.1-L2.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.2.1.2.1 GRL2.3 (Initial and last-used states of
      *> data). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. UNDECIDED: the confirmation pass asked
      *> whether the text decides the outcome: Does the 2002 text give
      *> any outcome a program can observe in its output (not terminal
      *> rendering) by which the attributes set from a screen
      *> description entry could be checked? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRATTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ABCDE".
       01 WS-NUM  PIC 9(3) VALUE 42.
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
           DISPLAY WS-NUM
           DISPLAY "DONE"
           STOP RUN.
