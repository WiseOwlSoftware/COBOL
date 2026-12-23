      *>--- conformance-case
      *> id: 2002-SR-8_5_3_1-p2
      *> rules: [2002-SR-8.5.3.1-p2, 2014-SR-8.5.3.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3.1 p2 (Types). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WEAKTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF PIC 9(3).
       01 REC-T TYPEDEF.
          05 X PIC X(2).
          05 Y PIC 9(2).
       01 A TYPE AMT-T.
       01 R TYPE REC-T.
       01 B PIC X(3).
       01  A-E PIC ZZ9.
       01  Y-E1 PIC Z9.
       PROCEDURE DIVISION.
           MOVE 42 TO A
           MOVE A TO B
           DISPLAY B
           ADD 1 TO A
           MOVE A TO A-E
           DISPLAY A-E
           MOVE "AB12" TO R
           DISPLAY X OF R
           ADD 1 TO Y OF R
           MOVE Y OF R TO Y-E1
           DISPLAY Y-E1
           STOP RUN.
