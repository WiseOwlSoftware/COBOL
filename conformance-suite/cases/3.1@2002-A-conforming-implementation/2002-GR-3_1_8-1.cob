      *>--- conformance-case
      *> id: 2002-GR-3_1_8-1
      *> rules: [2002-GR-3.1.8-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:3.1.8 GR1 (A conforming implementation). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 3.1.8: a conforming implementation may include
      *> "documented language elements not defined in this International
      *> Standard"; standard-only programs must still run as defined;
      *> what the text leaves to the implementor, which this test does
      *> not show: GR1 leaves which extensions exist, and their syntax
      *> and effect, wholly to the implementor. No program can portably
      *> show an extension, only that standard-only text is accepted and
      *> runs as the standard says; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDONLY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 12.
       01 WS-B PIC 9(3) VALUE 30.
       01 WS-C PIC 9(3) VALUE 0.
       01 WS-E PIC ZZ9.
       01 WS-TXT PIC X(13) VALUE SPACES.
       PROCEDURE DIVISION.
           ADD WS-A WS-B GIVING WS-C
           MOVE WS-C TO WS-E
           DISPLAY "SUM=" WS-E
           MOVE "STANDARD ONLY" TO WS-TXT
           DISPLAY WS-TXT
           STOP RUN.
