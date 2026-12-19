      *>--- conformance-case
      *> id: 2002-GR-8_5_2_4-2
      *> rules: [2002-GR-8.5.2.4-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.4 GR2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: 8.5.2.4 GR2: an elementary
      *> item with a VALUE clause containing a boolean literal and
      *> without PICTURE is boolean; the suite never DISPLAYs a boolean
      *> item; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLNOPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ITEM VALUE B"1011".
       PROCEDURE DIVISION.
           IF B-ITEM = B"1011"
               DISPLAY "BOOLEAN EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF B-ITEM NOT = B"0011"
               DISPLAY "BOOLEAN DIFFERS"
           ELSE
               DISPLAY "WRONG EQUAL"
           END-IF
           STOP RUN.
