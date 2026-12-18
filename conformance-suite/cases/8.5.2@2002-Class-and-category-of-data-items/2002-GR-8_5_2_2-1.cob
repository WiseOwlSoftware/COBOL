      *>--- conformance-case
      *> id: 2002-GR-8_5_2_2-1
      *> rules: [2002-GR-8.5.2.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.2 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNUMCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-ITEM     PIC X(5).
       01  M-ITEM     PIC AX9.
       01  N-ITEM     PIC 999 VALUE 123.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO A-ITEM
           DISPLAY "[" A-ITEM "]"
           MOVE N-ITEM TO A-ITEM
           DISPLAY "[" A-ITEM "]"
           MOVE "Q" TO M-ITEM
           DISPLAY "[" M-ITEM "]"
           MOVE "ABCDEFG" TO A-ITEM
           DISPLAY "[" A-ITEM "]"
           STOP RUN.
