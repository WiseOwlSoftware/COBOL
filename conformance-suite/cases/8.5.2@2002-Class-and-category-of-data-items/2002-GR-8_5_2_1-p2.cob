      *>--- conformance-case
      *> id: 2002-GR-8_5_2_1-p2
      *> rules: [2002-GR-8.5.2.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.1 p2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WEAK: 8.5.2.1: a PIC A item is an
      *> alphabetic data item. Truncation and ALPHABETIC on "ABCD" give
      *> the same lines for PIC X(4), so the category never shows; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
