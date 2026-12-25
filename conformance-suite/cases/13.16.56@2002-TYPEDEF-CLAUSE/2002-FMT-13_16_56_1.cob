      *>--- conformance-case
      *> id: 2002-FMT-13_16_56_1
      *> rules: [2002-FMT-13.16.56.1, 2014-FMT-13.18.58.1,
      *>    2002-FMT-13.14.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.56.1 (TYPEDEF clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDEFPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MONEY-T IS TYPEDEF PIC 9(3).
       01 AMT TYPE MONEY-T.
       PROCEDURE DIVISION.
           MOVE 42 TO AMT.
           DISPLAY AMT.
           STOP RUN.
