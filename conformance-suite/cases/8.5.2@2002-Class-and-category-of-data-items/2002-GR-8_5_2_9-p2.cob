      *>--- conformance-case
      *> id: 2002-GR-8_5_2_9-p2
      *> rules: [2002-GR-8.5.2.9-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.9 p2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: 8.5.2.9: an item numeric by
      *> its PICTURE is a numeric data item; DISPLAY of an unedited
      *> numeric item has an implementor-defined device form (14.9.11.4
      *> GR1); by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N          PIC 9(3) VALUE 5.
       01  E          PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 7 TO N
           MOVE N TO E
           DISPLAY E
           IF N IS NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF
           STOP RUN.
