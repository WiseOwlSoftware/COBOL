      *>--- conformance-case
      *> id: 2002-GR-8_4_1_2_3-1
      *> rules: [2002-GR-8.4.1.2.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.2.3 GR1 (Subscripts). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBSCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TV PIC X(10) VALUE "1020304050".
       01 TR REDEFINES TV.
          05 T PIC 99 OCCURS 5 TIMES INDEXED BY IX.
       01 N PIC 9 VALUE 2.
       01 S PIC 999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE S = FUNCTION SUM(T(ALL))
           DISPLAY S
           DISPLAY T(N * 2 - 1)
           DISPLAY T(N + 3)
           SET IX TO 2
           DISPLAY T(IX + 2)
           DISPLAY T(IX - 1)
           DISPLAY T(IX)
           STOP RUN.
