      *>--- conformance-case
      *> id: 2002-GR-8_5_2_2-3
      *> rules: [2002-GR-8.5.2.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.2 GR3 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: 8.5.2.2 GR3: an alphanumeric
      *> group item is of category alphanumeric, so G is a valid
      *> argument to UPPER-CASE and REVERSE; but G holds numeric G2 and
      *> is read back as characters; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G1 PIC X(3).
          05 G2 PIC X(3).
       PROCEDURE DIVISION.
           MOVE "ab" TO G1
           MOVE "123" TO G2
           DISPLAY "[" FUNCTION UPPER-CASE(G) "]"
           DISPLAY "[" FUNCTION REVERSE(G) "]"
           STOP RUN.
