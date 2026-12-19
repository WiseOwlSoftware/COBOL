      *>--- conformance-case
      *> id: SR-8_4_3_1_3-3
      *> rules: [SR-8.4.3.1.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.1.3 SR3 (Identifier). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 ENT OCCURS 3 TIMES.
             10 VAL PIC X(2).
       01 GRP-B.
          05 ENT OCCURS 3 TIMES.
             10 VAL PIC X(2).
       01 IX PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           MOVE "A1A2A3" TO GRP-A
           MOVE "B1B2B3" TO GRP-B
           DISPLAY VAL OF GRP-A (2)
           DISPLAY VAL OF ENT OF GRP-B (3)
           MOVE "ZZ" TO VAL IN GRP-B (1)
           DISPLAY GRP-B
           DISPLAY VAL IN ENT IN GRP-A (IX + 1)
           STOP RUN.
