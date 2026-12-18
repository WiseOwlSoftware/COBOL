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
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N    PIC 9(3) VALUE 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 5 TO N.
           DISPLAY N.
           IF N IS NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF.
           MOVE 0 TO N.
           DISPLAY "[" N "]".
           STOP RUN.
