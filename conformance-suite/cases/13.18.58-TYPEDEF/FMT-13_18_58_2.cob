      *>--- conformance-case
      *> id: FMT-13_18_58_2
      *> rules: [FMT-13.18.58.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.58.2 (TYPEDEF clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDEFPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AMOUNT-T IS TYPEDEF PIC 9(4).
       01  GROUP-T IS TYPEDEF STRONG.
           05  G-A PIC X(3).
           05  G-B PIC 9(2).
       01  A1 TYPE AMOUNT-T.
       01  A2 TYPE AMOUNT-T.
       01  R1 TYPE GROUP-T.
       01  R2 TYPE GROUP-T.
       01  G-B-E1 PIC Z9.
       01  G-B-E2 PIC Z9.
       PROCEDURE DIVISION.
           MOVE 42 TO A1
           MOVE 1000 TO A2
           ADD A1 TO A2
           DISPLAY A1
           DISPLAY A2
           MOVE "ABC" TO G-A OF R1
           MOVE 7 TO G-B OF R1
           MOVE G-B OF R1 TO G-B-E1
           DISPLAY G-A OF R1 G-B-E1
           MOVE R1 TO R2
           MOVE G-B OF R2 TO G-B-E2
           DISPLAY G-A OF R2 G-B-E2
           STOP RUN.
