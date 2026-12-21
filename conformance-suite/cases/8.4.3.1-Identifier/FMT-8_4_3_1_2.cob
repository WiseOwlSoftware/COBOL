      *>--- conformance-case
      *> id: FMT-8_4_3_1_2
      *> rules: [FMT-8.4.3.1.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.1.2 (Identifier). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 ITEM PIC X(5) OCCURS 3 TIMES.
       01 W PIC X(10) VALUE "ABCDEFGHIJ".
       PROCEDURE DIVISION.
           MOVE "ONE" TO ITEM OF GRP (1)
           MOVE "TWO" TO ITEM OF GRP (2)
           MOVE "THREE" TO ITEM (3)
           DISPLAY ITEM OF GRP (3)
           DISPLAY ITEM OF GRP (1) (1:3)
           DISPLAY W (3:4)
           DISPLAY ITEM (3) (2:3)
           DISPLAY FUNCTION UPPER-CASE ("abc")
           DISPLAY FUNCTION REVERSE (W) (1:3)
           STOP RUN.
