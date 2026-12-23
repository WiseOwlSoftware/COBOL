      *>--- conformance-case
      *> id: GR-8_5_2_5-2
      *> rules: [GR-8.5.2.5-2, 2014-GR-8.5.2.4-2, GR-8.5.2.5-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.2.5 GR2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B-ITEM VALUE B"101".
       PROCEDURE DIVISION.
           DISPLAY B-ITEM
           IF B-ITEM = B"101"
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           STOP RUN.
