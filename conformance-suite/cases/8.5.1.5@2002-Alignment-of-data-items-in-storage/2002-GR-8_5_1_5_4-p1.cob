      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_4-p1
      *> rules: [2002-GR-8.5.1.5.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.4 p1 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Storage of display items 'need not respect these
      *> natural boundaries'; without SYNC each display item sits at the
      *> next byte, so G is 8 bytes and B begins at byte 7; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X VALUE "Q".
          05 N PIC 9(5) VALUE 12345.
          05 B PIC XX VALUE "YZ".
       01 L PIC Z9.
       01 E PIC Z(4)9.
       PROCEDURE DIVISION.
           DISPLAY G(1:1)
           DISPLAY G(7:2)
           MOVE N TO E
           DISPLAY E
           MOVE FUNCTION LENGTH(G) TO L
           DISPLAY L
           STOP RUN.
