      *>--- conformance-case
      *> id: 2002-GR-8_5_2_3-p2
      *> rules: [2002-GR-8.5.2.3-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.3 p2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANEDIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE   PIC XX/XX/XXXX.
       01 WS-BLANK  PIC XXBXX.
       01 WS-ZERO   PIC XX0XX.
       01 WS-SRC    PIC X(8) VALUE "12252002".
       01 WS-OUT    PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-SRC TO WS-DATE
           MOVE WS-DATE TO WS-OUT
           DISPLAY WS-OUT
           MOVE "ABCD" TO WS-BLANK
           DISPLAY "[" WS-BLANK "]"
           MOVE "ABCD" TO WS-ZERO
           DISPLAY WS-ZERO
           STOP RUN.
