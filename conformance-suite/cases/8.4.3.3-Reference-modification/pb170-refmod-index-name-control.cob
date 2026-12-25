      *>--- conformance-case
      *> id: pb170-refmod-index-name-control
      *> rules: [SR-8.4.3.3.3-4, 2014-SR-8.4.2.3.2-4,
      *>    2002-SR-8.4.2.3.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb170-refmod-index-name:
      *> the leftmost position is a numeric data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB170N6C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W  PIC X(5) VALUE "ABCDE".
       01 R  PIC X(2).
       01 I  PIC 9 VALUE 2.
       01 T.
          05 E PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN.
           SET IX TO 2
           MOVE W(I:2) TO R
           DISPLAY R
           STOP RUN.
