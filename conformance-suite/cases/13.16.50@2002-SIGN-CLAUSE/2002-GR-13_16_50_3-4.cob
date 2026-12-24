      *>--- conformance-case
      *> id: 2002-GR-13_16_50_3-4
      *> rules: [GR-13.18.52.4-4, 2002-GR-13.16.50.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.50.3 GR4 (SIGN clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:13.18.52.4 GR4 keeps the rule: without a SIGN clause the
      *> implementor chooses the position and form of the sign, not
      *> whether N has one. Fails if N loses its sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(3).
       01 E PIC -9(3).
       PROCEDURE DIVISION.
           MOVE -42 TO N
           IF N < 0
               DISPLAY "NEGATIVE"
           ELSE
               DISPLAY "NOT NEGATIVE"
           END-IF
           MOVE N TO E
           DISPLAY E
           STOP RUN.
