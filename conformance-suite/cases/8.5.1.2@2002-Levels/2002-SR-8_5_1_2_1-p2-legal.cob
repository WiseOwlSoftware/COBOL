      *>--- conformance-case
      *> id: 2002-SR-8_5_1_2_1-p2-legal
      *> rules: [2002-SR-8.5.1.2.1-p2, 2014-GR-8.5.1.2-p3,
      *>    2014-SR-8.5.1.2.1-p1, 2014-SR-8.5.1.2.1-p2,
      *>    2002-GR-8.5.1.2-p3, 2002-SR-8.5.1.2.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.2.1 p2 (Levels). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           03  GRP-A.
               07  A1      PIC X VALUE "A".
               07  A2      PIC X VALUE "B".
           03  ITEM-C      PIC X VALUE "C".
           03  GRP-D.
               05  D1      PIC XX VALUE "DE".
       01  OTHER-REC       PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" GRP-A "]"
           DISPLAY "[" GRP-D "]"
           DISPLAY "[" REC "]"
           STOP RUN.
