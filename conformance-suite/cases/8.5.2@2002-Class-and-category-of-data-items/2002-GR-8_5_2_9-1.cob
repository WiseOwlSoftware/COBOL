      *>--- conformance-case
      *> id: 2002-GR-8_5_2_9-1
      *> rules: [2002-GR-8.5.2.9-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.9 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: 8.5.2.9 GR1 makes PIC 9(3)
      *> without BLANK WHEN ZERO numeric. The test DISPLAYs that
      *> unedited numeric item, whose device form is the implementor's
      *> choice; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N    PIC 9(3) VALUE 12.
       01  E    PIC ZZ9.
       01  B    PIC 9(3) VALUE 0 BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 5 TO N.
           MOVE N TO E.
           DISPLAY "[" E "]".
           IF N IS NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF.
           MOVE 0 TO N.
           IF N IS NUMERIC
               DISPLAY "ZERO NUMERIC"
           ELSE
               DISPLAY "ZERO NOT NUMERIC"
           END-IF.
           MOVE N TO E.
           DISPLAY "[" E "]".
           MOVE 0 TO B.
           DISPLAY "[" B "]".
           STOP RUN.
