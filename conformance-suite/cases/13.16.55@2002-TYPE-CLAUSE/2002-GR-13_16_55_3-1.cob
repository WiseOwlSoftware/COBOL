      *>--- conformance-case
      *> id: 2002-GR-13_16_55_3-1
      *> rules: [2002-GR-13.16.55.3-1, 2014-GR-13.18.57.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.3 GR1 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEDEMO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF PIC 9(3).
       01 PAIR-T TYPEDEF.
          05 P-A PIC X(2).
          05 P-B PIC 9(2).
       01 AMT TYPE AMT-T.
       01 PR TYPE PAIR-T.
       01  AMT-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 7 TO AMT
           MOVE AMT TO AMT-E
           DISPLAY AMT-E
           MOVE "AB" TO P-A OF PR
           MOVE 5 TO P-B OF PR
           DISPLAY PR
           STOP RUN.
