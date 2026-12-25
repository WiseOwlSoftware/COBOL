      *>--- conformance-case
      *> id: 2002-GR-8_5_2_10-1
      *> rules: [2002-GR-8.5.2.10-1, 2014-GR-8.5.2.11-1,
      *>    2014-GR-14.9.24.3-5, 2002-GR-14.8.24.3-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.2.10 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: Portability rule: the
      *> program must never DISPLAY an unedited numeric item. Line 16
      *> DISPLAYs WS-INT, PIC 9(4); 14.9.11.4 GR1 leaves its device form
      *> to the implementor; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> The last two lines: §2014:14.9.24.3 GR5, a numeric-edited item
      *> moved to a numeric-edited one is de-edited, so $1,234.56 has
      *> the value 1234.56 and is edited again, without the currency
      *> sign and the comma, and one decimal place is cut off.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ED   PIC ZZZ9.99.
       01 WS-X    PIC X(7).
       01 WS-INT  PIC 9(4) VALUE ZERO.
       01 WS-OUT  PIC -(5)9.99.
       01 WS-CUR  PIC $$,$$9.99.
       01 WS-SHORT PIC ZZZZ9.9.
       PROCEDURE DIVISION.
           MOVE 123.45 TO WS-ED
           DISPLAY "[" WS-ED "]"
           MOVE WS-ED TO WS-X
           DISPLAY "[" WS-X "]"
           MOVE 7 TO WS-ED
           DISPLAY "[" WS-ED "]"
           MOVE WS-ED TO WS-INT
           MOVE WS-INT TO WS-OUT
           DISPLAY "[" WS-OUT "]"
           MOVE 1234.56 TO WS-CUR
           DISPLAY "[" WS-CUR "]"
           MOVE WS-CUR TO WS-SHORT
           DISPLAY "[" WS-SHORT "]"
           STOP RUN.
