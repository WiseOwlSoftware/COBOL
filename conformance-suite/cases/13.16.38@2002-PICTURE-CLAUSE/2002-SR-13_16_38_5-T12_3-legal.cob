      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-T12_3-legal
      *> rules: [2002-SR-13.16.38.5-T12.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 Table 12 row 3 (PICTURE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICDOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC      PIC 99V99 VALUE 12.34.
       01  ED-B     PIC 99B.99.
       01  ED-Z     PIC 990.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SRC TO ED-B
           MOVE SRC TO ED-Z
           DISPLAY "[" ED-B "]"
           DISPLAY "[" ED-Z "]"
           STOP RUN.
