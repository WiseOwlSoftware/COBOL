      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-T12_4-legal
      *> rules: [2002-SR-13.16.38.5-T12.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 Table 12 row 4 (PICTURE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICPLUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC     PIC S9(3).
       01 WS-ED      PIC +999.
       PROCEDURE DIVISION.
           MOVE 123 TO WS-SRC
           MOVE WS-SRC TO WS-ED
           DISPLAY WS-ED
           MOVE -45 TO WS-SRC
           MOVE WS-SRC TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
