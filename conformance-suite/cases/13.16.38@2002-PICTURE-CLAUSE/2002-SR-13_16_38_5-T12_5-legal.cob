      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-T12_5-legal
      *> rules: [2002-SR-13.16.38.5-T12.5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 Table 12 row 5 (PICTURE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICZ5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1  PIC ZZ,ZZ9.
       01  E2  PIC +Z,ZZ9.99.
       01  E3  PIC +ZZZ9.
       01  E4  PIC $ZZZ9.
       01  E5  PIC ZZZZ9.
       PROCEDURE DIVISION.
           MOVE 123 TO E1
           DISPLAY "[" E1 "]"
           MOVE 1234.5 TO E2
           DISPLAY "[" E2 "]"
           MOVE -5 TO E3
           DISPLAY "[" E3 "]"
           MOVE 42 TO E4
           DISPLAY "[" E4 "]"
           MOVE 7 TO E5
           DISPLAY "[" E5 "]"
           STOP RUN.
