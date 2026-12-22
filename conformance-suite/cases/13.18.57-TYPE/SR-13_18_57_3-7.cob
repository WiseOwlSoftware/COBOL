      *>--- conformance-case
      *> id: SR-13_18_57_3-7
      *> rules: [SR-13.18.57.3-7, 2014-FMT-13.5.1, 2014-SR-13.18.57.2-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.57.3 SR7 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T77TYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF PIC 9(3).
       77 W TYPE AMT-T.
       PROCEDURE DIVISION.
           MOVE 42 TO W
           DISPLAY W
           ADD 1 TO W
           DISPLAY W
           MOVE 1234 TO W
           DISPLAY W
           STOP RUN.
