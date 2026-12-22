      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-8-legal
      *> rules: [2014-SR-13.18.40.2-8]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR8 (PICTURE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3505.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 1.
       01  B PIC --.
       01  C PIC *.
       01  D PIC Z.
       01  E PIC A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"1" TO A.
           MOVE -5 TO B.
           MOVE 0 TO C.
           MOVE 7 TO D.
           MOVE "Q" TO E.
           DISPLAY "[" A "][" B "][" C "][" D "][" E "]".
           STOP RUN.
