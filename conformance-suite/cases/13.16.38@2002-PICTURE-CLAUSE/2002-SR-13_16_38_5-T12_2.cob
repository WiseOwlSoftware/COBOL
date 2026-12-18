      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-T12_2
      *> rules: [2002-SR-13.16.38.5-T12.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 Table 12 row 2 (PICTURE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC +$999.99.
       01 E2 PIC -$999.99.
       PROCEDURE DIVISION.
           MOVE 12.5 TO E1
           DISPLAY E1
           MOVE -12.5 TO E1
           DISPLAY E1
           MOVE 7 TO E2
           DISPLAY E2
           MOVE -7 TO E2
           DISPLAY E2
           STOP RUN.
