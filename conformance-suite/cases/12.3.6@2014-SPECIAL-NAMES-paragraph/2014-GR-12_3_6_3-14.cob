      *>--- conformance-case
      *> id: 2014-GR-12_3_6_3-14
      *> rules: [2014-GR-12.3.6.3-14]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.3 GR14 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021G14L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC +$ZZZZZZ9.99 LOCALE IS US SIZE IS 20.
       01 N PIC S9(7)V99 VALUE 1234,50.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N TO A
           DISPLAY "[" A "]"
           MOVE ZERO TO N
           MOVE A TO N
           IF N = 1234,50
               DISPLAY "DPC OK"
           ELSE
               DISPLAY "DPC BAD"
           END-IF
           STOP RUN.
