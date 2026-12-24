      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-16
      *> rules: [2002-GR-14.8.10.3-16]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR16 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: Format 1 is DISPLAY {identifier-1|literal-1}...
      *> [UPON] [WITH NO ADVANCING] [END-DISPLAY]; ON/NOT ON EXCEPTION
      *> is only in Format 2 (screen); what the text leaves to the
      *> implementor, which this test does not show: GR16 can govern
      *> only the screen format, and B.3 says 'the screen section, ...
      *> and the screen format of the DISPLAY statement are dependent on
      *> the functionality of the processor', so support and success are
      *> open (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPNOEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SW    PIC 9 VALUE 0.
       01 WS-FLAG  PIC X VALUE SPACE.
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 SCR-1.
          05 LINE 1 COLUMN 1 VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-SW = 1
               DISPLAY SCR-1
                   ON EXCEPTION
                       MOVE "E" TO WS-FLAG
                   NOT ON EXCEPTION
                       MOVE "N" TO WS-FLAG
               END-DISPLAY
           END-IF
           DISPLAY RESULT-GAP
           DISPLAY "ACCEPTED"
           STOP RUN.
