      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-6-legal
      *> rules: [SR-13.18.63.3-10, 2002-SR-13.16.61.2-6,
      *>    2014-SR-13.18.63.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR10: the literal of an item of category
      *> boolean is a boolean literal, no longer than the PICTURE; a
      *> literal of a bit group item "shall not exceed the size of the
      *> group item". Two elementary items and a bit group have a
      *> literal of their full size: the group of 2 and 3 positions one
      *> of 5, whose first two go to G-1 and the rest to G-2.
      *> §2014:13.18.63.2 SR6 and §2002:13.16.61.2 SR6 are the same.
      *> Fails if a boolean literal is refused, or gives another value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ITEM PIC 1(4) VALUE B"1010".
       01 B-ONE  PIC 1 VALUE B"1".
       01 B-GRP GROUP-USAGE BIT VALUE B"10110".
          05 G-1 PIC 1(2) USAGE BIT.
          05 G-2 PIC 1(3) USAGE BIT.
       PROCEDURE DIVISION.
           IF B-ITEM = B"1010"
               DISPLAY "B-ITEM 1010"
           ELSE
               DISPLAY "B-ITEM OTHER"
           END-IF
           IF B-ONE = B"1"
               DISPLAY "B-ONE 1"
           ELSE
               DISPLAY "B-ONE OTHER"
           END-IF
           IF G-1 = B"10" AND G-2 = B"110"
               DISPLAY "B-GRP 10 110"
           ELSE
               DISPLAY "B-GRP OTHER"
           END-IF
           STOP RUN.
