      *>--- conformance-case
      *> id: GR-14_6_4-4
      *> rules: [GR-14.6.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.4 GR4 (Execution). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBEVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 T.
          05 B PIC 9 OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           MOVE ZERO TO B(1) B(2) B(3)
           MOVE 2 TO I B(I)
           DISPLAY B(1) B(2) B(3)
           DISPLAY I
           STOP RUN.
