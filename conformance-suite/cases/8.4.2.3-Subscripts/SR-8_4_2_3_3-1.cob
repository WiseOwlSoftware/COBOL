      *>--- conformance-case
      *> id: SR-8_4_2_3_3-1
      *> rules: [SR-8.4.2.3.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.2.3.3 SR1 (Subscripts). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 ENT OCCURS 3 TIMES PIC X(2).
       01 GRP-B.
          05 ENT OCCURS 3 TIMES PIC X(2).
       01 GRP-C.
          05 FLG OCCURS 2 TIMES PIC X.
             88 ON-F VALUE "Y".
       01 GRP-D.
          05 FLG OCCURS 2 TIMES PIC X.
             88 ON-F VALUE "Y".
       PROCEDURE DIVISION.
           MOVE "A1" TO ENT OF GRP-A (1)
           MOVE "A2" TO ENT OF GRP-A (2)
           MOVE "A3" TO ENT OF GRP-A (3)
           MOVE "B1" TO ENT OF GRP-B (1)
           MOVE "B2" TO ENT OF GRP-B (2)
           MOVE "B3" TO ENT OF GRP-B (3)
           MOVE "N" TO FLG OF GRP-C (1)
           MOVE "Y" TO FLG OF GRP-C (2)
           MOVE "Y" TO FLG OF GRP-D (1)
           MOVE "N" TO FLG OF GRP-D (2)
           DISPLAY ENT OF GRP-A (2) ENT OF GRP-B (3)
           IF ON-F OF GRP-C (2)
              DISPLAY "C2 ON"
           ELSE
              DISPLAY "C2 OFF"
           END-IF
           IF ON-F OF GRP-D (2)
              DISPLAY "D2 ON"
           ELSE
              DISPLAY "D2 OFF"
           END-IF
           STOP RUN.
