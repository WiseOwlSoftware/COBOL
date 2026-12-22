      *>--- conformance-case
      *> id: 2014-GR-13_18_60_3-1
      *> rules: [2014-GR-13.18.60.3-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.3 GR1 (USAGE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUGR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE COMP.
           05  A PIC 9(2) VALUE 7.
           05  B PIC 9(2) VALUE 9.
       01  H USAGE INDEX.
           05  H1.
       01  A-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE A TO A-E.
           DISPLAY "A=" A-E.
           MOVE SPACES TO G.
           IF G = SPACES DISPLAY "G-SPACES" END-IF.
           MOVE ALL "Z" TO H.
           IF H = ALL "Z" DISPLAY "H-Z" END-IF.
           STOP RUN.
