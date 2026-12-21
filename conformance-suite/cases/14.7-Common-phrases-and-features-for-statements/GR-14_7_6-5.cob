      *>--- conformance-case
      *> id: GR-14_7_6-5
      *> rules: [GR-14.7.6-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.7.6 GR5 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRSKIP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 X PIC X(3).
          05 G OCCURS 1.
             10 Y PIC X(3).
          05 W PIC X(3).
          05 R REDEFINES W.
             10 Z PIC X(3).
       01 DST.
          05 X PIC X(3).
          05 G OCCURS 1.
             10 Y PIC X(3).
          05 R.
             10 Z PIC X(3).
       PROCEDURE DIVISION.
           MOVE "AAA" TO X OF SRC
           MOVE "BBB" TO Y OF SRC (1)
           MOVE "CCC" TO W OF SRC
           MOVE "..." TO X OF DST
           MOVE "..." TO Y OF DST (1)
           MOVE "---" TO Z OF DST
           MOVE CORRESPONDING SRC TO DST
           DISPLAY X OF DST
           DISPLAY Y OF DST (1)
           DISPLAY Z OF DST
           STOP RUN.
