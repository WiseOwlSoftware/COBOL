      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-7-legal
      *> rules: [2002-SR-13.16.55.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR7 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T IS TYPEDEF PIC 9(3).
       77 W-AMT TYPE AMT-T.
       PROCEDURE DIVISION.
           MOVE 1234 TO W-AMT
           DISPLAY W-AMT
           ADD 5 TO W-AMT
           DISPLAY W-AMT
           STOP RUN.
