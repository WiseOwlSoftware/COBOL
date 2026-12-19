      *>--- conformance-case
      *> id: SR-13_10_3-3
      *> rules: [SR-13.10.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR3 (Constant entry). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(7) OCCURS 3 TIMES.
          05 G OCCURS 2 TIMES.
             10 H PIC X(4) OCCURS 2 TIMES.
       01 C-LEN CONSTANT AS LENGTH OF E(2).
       01 D-LEN CONSTANT AS LENGTH OF H(1, 2).
       01 W-OUT PIC 9(2).
       PROCEDURE DIVISION.
           MOVE C-LEN TO W-OUT
           DISPLAY W-OUT
           MOVE D-LEN TO W-OUT
           DISPLAY W-OUT
           STOP RUN.
