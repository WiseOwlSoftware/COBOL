      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-13
      *> rules: [2002-GR-13.16.61.3-13, 2014-GR-13.18.63.3-13]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR13 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The TO phrase ends the repetition: "This repetition is done
      *> until the table element identified by subscript-2 is
      *> initialized", so the A of U fills the elements 1 to 3 and the
      *> fourth keeps the Z of the FROM phrase before it. Fails with
      *> AAAA if the literals are repeated to the end of the table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 6 TIMES PIC X
                VALUE "A" "B" FROM (1) TO (5).
       01 U.
          05 F OCCURS 4 TIMES PIC X
                VALUES ARE "Z" FROM (4) "A" FROM (1) TO (3).
       PROCEDURE DIVISION.
           DISPLAY T(1:5)
           DISPLAY E(1) E(2) E(3) E(4) E(5)
           DISPLAY F(1) F(2) F(3) F(4)
           STOP RUN.
