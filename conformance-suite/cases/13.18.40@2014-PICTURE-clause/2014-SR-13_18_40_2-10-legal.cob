      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-10-legal
      *> rules: [2014-SR-13.18.40.2-10]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR10 (PICTURE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3510.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9.9.9.
       01  B PIC 9,9.
       01  D PIC .$$.
       01  E PIC $,$$.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 123 TO A.
           MOVE 1,2 TO B.
           MOVE 5 TO D.
           MOVE ,25 TO E.
           DISPLAY "[" A "][" B "][" D "][" E "]".
           STOP RUN.
