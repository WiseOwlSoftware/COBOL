      *>--- conformance-case
      *> id: 2002-GR-8_5_4-1
      *> rules: [2002-GR-8.5.4-1, 2014-GR-8.5.4-p1, 2014-FMT-13.18.38.1,
      *>    2014-GR-8.5.4-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.4 GR1 (Data description and representation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> H holds a fixed item beside its table, so it is no zero-length
      *> item: its one character arrives. A compiler that takes the
      *> occurrence count of zero for the length of the group prints
      *> spaces for it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 G.
          05 E PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01 H.
          05 F PIC X VALUE "Z".
          05 E2 PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           MOVE "QRSTU" TO G
           MOVE 0 TO N
           MOVE G TO X
           DISPLAY "[" X "]"
           MOVE H TO X
           DISPLAY "[" X "]"
           STOP RUN.
