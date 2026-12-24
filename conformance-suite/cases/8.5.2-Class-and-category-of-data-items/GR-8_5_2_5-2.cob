      *>--- conformance-case
      *> id: GR-8_5_2_5-2
      *> rules: [GR-8.5.2.5-2, 2014-GR-8.5.2.4-2, GR-8.5.2.5-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.2.5 item 2 and §2014:8.5.2.4 item 2: an item with a
      *> VALUE clause of a boolean literal and no PICTURE clause is of
      *> category boolean. It has the three positions of the literal:
      *> 01 moved to it is filled with one boolean zero on the right.
      *> Fails if B-ITEM has another category (the boolean literals are
      *> refused, or the fill is a space or on the left) or another
      *> length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B-ITEM VALUE B"101".
       01  RX PIC X(3).
       PROCEDURE DIVISION.
           MOVE B-ITEM TO RX
           DISPLAY RX
           IF B-ITEM = B"101"
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           MOVE B"01" TO B-ITEM
           MOVE B-ITEM TO RX
           DISPLAY RX
           STOP RUN.
