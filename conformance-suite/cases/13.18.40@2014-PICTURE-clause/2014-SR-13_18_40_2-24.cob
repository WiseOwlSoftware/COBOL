      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-24
      *> rules: [2014-SR-13.18.40.2-24]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR24 (PICTURE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTL24.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC -$999.
       01  B PIC 999$+.
       01  C PIC 999$-.
       01  D PIC 999$DB.
       01  E PIC +$999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -12 TO A B C D E.
           DISPLAY "[" A "][" B "][" C "]".
           DISPLAY "[" D "][" E "]".
           STOP RUN.
