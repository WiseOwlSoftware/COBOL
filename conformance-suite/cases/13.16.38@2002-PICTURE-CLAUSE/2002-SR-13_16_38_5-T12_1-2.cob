      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-T12_1-2
      *> rules: [2002-SR-13.16.38.5-T12.1, 2014-SR-13.18.40.2-30,
      *>    2014-SR-13.18.40.2-31, 2014-SR-13.18.40.5-p9,
      *>    2014-SR-13.18.40.5-T12.1, 2014-SR-13.18.40.5-T12.5,
      *>    2014-SR-13.18.40.5-T12.3, 2014-SR-13.18.40.5-T12.2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 Table 12 row 1 (PICTURE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T12OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A   PIC 99   LOCALE IS US SIZE IS 2.
       01  B   PIC $9   LOCALE IS US SIZE IS 2.
       01  C   PIC 9.9  LOCALE IS US SIZE IS 3.
       01  D   PIC +9   LOCALE IS US SIZE IS 2.
       01  E   PIC Z9   LOCALE IS US SIZE IS 2.
       01  F   PIC +$9  LOCALE IS US SIZE IS 3.
       01  G   PIC $.99 LOCALE IS US SIZE IS 4.
       01  H   PIC +.99 LOCALE IS US SIZE IS 4.
       01  I   PIC Z.99 LOCALE IS US SIZE IS 4.
       01  J   PIC $Z9  LOCALE IS US SIZE IS 3.
       01  K   PIC .ZZ  LOCALE IS US SIZE IS 3.
       01  L   PIC +Z9  LOCALE IS US SIZE IS 3.
       01  M   PIC ZZ9  LOCALE IS US SIZE IS 3.
       PROCEDURE DIVISION.
           MOVE 5 TO A B C D E F J L M
           MOVE 0.25 TO G H I K
           DISPLAY "ROW9 [" A "][" B "][" C "][" D "][" E "]"
           DISPLAY "ROWCS [" F "]"
           DISPLAY "ROWDOT [" C "][" G "][" H "][" I "]"
           DISPLAY "ROWZ [" J "][" K "][" L "][" M "]"
           STOP RUN.
