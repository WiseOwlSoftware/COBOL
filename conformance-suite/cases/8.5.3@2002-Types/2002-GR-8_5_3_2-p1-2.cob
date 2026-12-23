      *>--- conformance-case
      *> id: 2002-GR-8_5_3_2-p1-2
      *> rules: [2002-GR-8.5.3.2-p1, 2014-GR-8.5.3.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3.2 p1 (Types). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w3 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-S TYPEDEF STRONG.
          05 SA PIC X(3) JUSTIFIED RIGHT.
          05 SB PIC S9(2) SIGN LEADING SEPARATE.
          05 SC PIC 9(2) BLANK WHEN ZERO.
       01 S TYPE T-S.
       01 L PIC 99.
       PROCEDURE DIVISION.
           MOVE "A" TO SA OF S
           MOVE -4 TO SB OF S
           MOVE 0 TO SC OF S
           MOVE FUNCTION LENGTH(S) TO L
           DISPLAY "[" SA OF S "][" SB OF S "][" SC OF S "] " L
           STOP RUN.
