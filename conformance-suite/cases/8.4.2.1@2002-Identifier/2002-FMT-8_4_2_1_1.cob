      *>--- conformance-case
      *> id: 2002-FMT-8_4_2_1_1
      *> rules: [2002-FMT-8.4.2.1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.1.1 (Identifier). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 TBL OCCURS 2 TIMES.
             10 ITEM PIC X(6).
       PROCEDURE DIVISION.
           MOVE "ABCDEF" TO ITEM IN GRP (1)
           MOVE "GHIJKL" TO ITEM OF TBL OF GRP (2)
           DISPLAY ITEM OF GRP (2) (2:3)
           DISPLAY ITEM (1)
           DISPLAY FUNCTION LOWER-CASE (ITEM (1))
           STOP RUN.
