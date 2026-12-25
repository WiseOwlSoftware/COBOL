      *>--- conformance-case
      *> id: 2002-GR-8_4_1_2_3-1
      *> rules: [2002-GR-8.4.1.2.3-1, 2014-SR-8.4.1.2.2-4,
      *>    2014-GR-8.4.1.2.3-1, 2014-SR-8.4.1.2.2-6,
      *>    2014-FMT-8.4.1.2.1, GR-8.4.2.3.4-1, 2002-FMT-8.4.1.2.1,
      *>    SR-8.4.2.3.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.2.3 GR1 (Subscripts). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the test DISPLAYs unedited numeric items S
      *> and T(...), whose device form ISO 14.9.11.4 GR1 leaves to the
      *> implementor; it must MOVE them to numeric-edited items; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBSCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TR.
          05 T PIC 99 OCCURS 5 TIMES INDEXED BY IX.
       01 N PIC 9 VALUE 2.
       01 S PIC 999 VALUE 0.
       01 E3 PIC ZZ9.
       01 E2 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 10 TO T(1)
           MOVE 20 TO T(2)
           MOVE 30 TO T(3)
           MOVE 40 TO T(4)
           MOVE 50 TO T(5)
           COMPUTE S = FUNCTION SUM(T(ALL))
           MOVE S TO E3
           DISPLAY E3
           MOVE T(N * 2 - 1) TO E2
           DISPLAY E2
           MOVE T(N + 3) TO E2
           DISPLAY E2
           SET IX TO 2
           MOVE T(IX + 2) TO E2
           DISPLAY E2
           MOVE T(IX - 1) TO E2
           DISPLAY E2
           MOVE T(IX) TO E2
           DISPLAY E2
           STOP RUN.
