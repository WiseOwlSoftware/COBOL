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
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC A(4).
       PROCEDURE DIVISION.
           MOVE "ABCDEF" TO X
           DISPLAY "[" X "]"
           IF X IS ALPHABETIC
               DISPLAY "ALPHABETIC"
           ELSE
               DISPLAY "NOT ALPHABETIC"
           END-IF
           STOP RUN.
