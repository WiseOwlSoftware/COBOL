      *>--- conformance-case
      *> id: 2002-SR-8_4_1_2_2-1
      *> rules: [2002-SR-8.4.1.2.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.2 SR1 (Subscripts). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 ITEM PIC X OCCURS 3 TIMES.
       01 GRP-B.
          05 ITEM PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           MOVE "ABC" TO GRP-A
           MOVE "XYZ" TO GRP-B
           DISPLAY ITEM OF GRP-A (2)
           DISPLAY ITEM IN GRP-B (3)
           STOP RUN.
