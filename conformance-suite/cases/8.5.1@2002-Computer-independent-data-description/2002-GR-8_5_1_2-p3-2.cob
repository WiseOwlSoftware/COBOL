      *>--- conformance-case
      *> id: 2002-GR-8_5_1_2-p3-2
      *> rules: [2002-GR-8.5.1.2-p3, 2014-GR-8.5.1.2-p1,
      *>    2014-GR-8.5.1.2-p3, 2002-GR-8.5.1.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.2 p3 (Computer independent data description). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.5.1.2 p3: groups may be combined into groups of one or
      *> more groups; a group of one elementary item is a group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ONEGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05  B.
               10  C.
                   15  D   PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           MOVE "XY" TO B
           DISPLAY A
           DISPLAY B
           DISPLAY C
           DISPLAY D
           STOP RUN.
