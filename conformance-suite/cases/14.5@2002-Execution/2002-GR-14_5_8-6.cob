      *>--- conformance-case
      *> id: 2002-GR-14_5_8-6
      *> rules: [2002-GR-14.5.8-6, 2014-GR-14.6.8.5-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.8 GR6 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLMV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B5 PIC 1(5) USAGE DISPLAY.
       01 B3 PIC 1(3) USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE B"101" TO B5
           DISPLAY B5
           MOVE B"110011" TO B3
           DISPLAY B3
           STOP RUN.
