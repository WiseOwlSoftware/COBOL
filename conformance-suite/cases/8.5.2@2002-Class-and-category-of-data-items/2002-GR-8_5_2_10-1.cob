      *>--- conformance-case
      *> id: 2002-GR-8_5_2_10-1
      *> rules: [2002-GR-8.5.2.10-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.10 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ED   PIC ZZZ9.99.
       01 WS-X    PIC X(7).
       01 WS-INT  PIC 9(4) VALUE ZERO.
       PROCEDURE DIVISION.
           MOVE 123.45 TO WS-ED
           DISPLAY "[" WS-ED "]"
           MOVE WS-ED TO WS-X
           DISPLAY "[" WS-X "]"
           MOVE 7 TO WS-ED
           DISPLAY "[" WS-ED "]"
           MOVE WS-ED TO WS-INT
           DISPLAY "[" WS-INT "]"
           STOP RUN.
