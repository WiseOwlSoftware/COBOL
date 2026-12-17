      *>--- conformance-case
      *> id: 2002-GR-13_16_50_3-4
      *> rules: [2002-GR-13.16.50.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.50.3 GR4 (SIGN clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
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
