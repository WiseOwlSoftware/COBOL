      *>--- conformance-case
      *> id: 2014-GR-7_2_1_4-2
      *> rules: [2014-GR-7.2.1.4-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.1.4 GR2 (Text manipulation elements). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWNB.
       REPLACE ==N"AB"== BY ==N"CD"== ==B"10"== BY ==B"01"==
           ==AB== BY ==ZZ== ==10== BY ==11== ==BX"A"== BY ==BX"5"==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(2) VALUE N"AB".
       01 B1 PIC 1(2) VALUE B"10".
       01 B2 PIC 1(4) VALUE BX"A".
       01 X1 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           DISPLAY N1
           DISPLAY B1
           DISPLAY B2
           DISPLAY X1
           STOP RUN.
