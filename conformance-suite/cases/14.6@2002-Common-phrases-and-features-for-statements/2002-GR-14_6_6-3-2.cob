      *>--- conformance-case
      *> id: 2002-GR-14_6_6-3-2
      *> rules: [2002-GR-14.6.6-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.6 GR3 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RND.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V9.
       01 E PIC 9.9.
       01 A PIC 9V99 VALUE 0.02.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = A * 2 + A * 2
           MOVE R TO E
           DISPLAY E
           COMPUTE R = A * 2 + A * 2
           MOVE R TO E
           DISPLAY E
           ADD A A A A GIVING R ROUNDED
           MOVE R TO E
           DISPLAY E
           STOP RUN.
