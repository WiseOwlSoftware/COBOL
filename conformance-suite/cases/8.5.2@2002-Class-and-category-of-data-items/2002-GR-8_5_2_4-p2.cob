      *>--- conformance-case
      *> id: 2002-GR-8_5_2_4-p2
      *> rules: [2002-GR-8.5.2.4-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.4 p2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: 8.5.2.4: an item described
      *> as boolean by its PICTURE is a boolean data item; the suite
      *> forbids DISPLAYing boolean items, so line 1 '101' is not
      *> portable; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAGS PIC 1(3).
       PROCEDURE DIVISION.
           MOVE B"101" TO FLAGS
           IF FLAGS = B"101"
               DISPLAY "BOOLEAN EQUAL"
           ELSE
               DISPLAY "BOOLEAN NOT EQUAL"
           END-IF
           IF FLAGS = B"100"
               DISPLAY "BOOLEAN EQUAL 100"
           ELSE
               DISPLAY "BOOLEAN NOT EQUAL 100"
           END-IF
           STOP RUN.
