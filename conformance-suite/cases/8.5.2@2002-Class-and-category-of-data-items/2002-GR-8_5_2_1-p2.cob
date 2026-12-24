      *>--- conformance-case
      *> id: 2002-GR-8_5_2_1-p2
      *> rules: [2002-GR-8.5.2.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.5.2.1 p2: "Such an item is referred to as an
      *> alphabetic data item." The item is described with a PICTURE of
      *> A. INITIALIZE REPLACING ALPHABETIC changes only items of the
      *> category alphabetic, so the line [WXYZ] shows the category; a
      *> compiler that gives the item another category leaves ABCD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A1 PIC A(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           INITIALIZE G REPLACING ALPHABETIC DATA BY "WXYZ"
           DISPLAY "[" A1 "]"
           STOP RUN.
