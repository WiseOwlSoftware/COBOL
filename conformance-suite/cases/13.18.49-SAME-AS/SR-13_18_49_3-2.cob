      *>--- conformance-case
      *> id: SR-13_18_49_3-2
      *> rules: [SR-13.18.49.3-2, 2014-SR-13.18.49.2-2,
      *>    2014-SR-13.18.49.2-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.49.3 SR2 (SAME AS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TMPL.
          05 FA PIC X(3).
          05 FB PIC 9(2).
       01 GRP.
          05 G1 SAME AS TMPL.
          05 G2 PIC X(2).
       01  FB-E1 PIC Z9.
       PROCEDURE DIVISION.
           MOVE "ABC" TO FA OF G1
           MOVE 42 TO FB OF G1
           MOVE "XY" TO G2
           DISPLAY GRP
           DISPLAY FA OF G1
           MOVE FB OF G1 TO FB-E1
           DISPLAY FB-E1
           STOP RUN.
