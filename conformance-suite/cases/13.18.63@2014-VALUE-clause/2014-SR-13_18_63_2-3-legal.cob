      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-3-legal
      *> rules: [2014-SR-13.18.63.2-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.63.2 SR3 (VALUE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(3) VALUE -5.
          88 NEG VALUE -9 THRU -1.
       01 G.
          05 T PIC S9 OCCURS 3 VALUE +2 FROM (1) TO (3).
       01 N-E PIC -ZZ9.
       01 T-E PIC +9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N TO N-E
           MOVE T (3) TO T-E
           DISPLAY "N=" N-E " T=" T-E
           IF NEG DISPLAY "NEG" END-IF
           STOP RUN.
