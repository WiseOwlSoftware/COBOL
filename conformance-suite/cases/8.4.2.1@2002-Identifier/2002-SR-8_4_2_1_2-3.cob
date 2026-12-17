      *>--- conformance-case
      *> id: 2002-SR-8_4_2_1_2-3
      *> rules: [2002-SR-8.4.2.1.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.1.2 SR3 (Identifier). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 ITEM PIC X(3) OCCURS 3 TIMES.
       01 N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           MOVE "AAA" TO ITEM OF GRP (1)
           MOVE "BBB" TO ITEM OF GRP (2)
           MOVE "CCC" TO ITEM OF GRP (3)
           DISPLAY ITEM OF GRP (2)
           DISPLAY ITEM OF GRP (N)
           DISPLAY ITEM OF GRP (N - 2)
           STOP RUN.
