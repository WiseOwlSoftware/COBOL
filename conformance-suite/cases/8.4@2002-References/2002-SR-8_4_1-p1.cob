      *>--- conformance-case
      *> id: 2002-SR-8_4_1-p1
      *> rules: [2002-SR-8.4.1-p1, 2014-SR-8.4.1-p1, SR-8.4.2.1-p1,
      *>    GR-8.4.3.1.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.1 p1 (References). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:8.4.2.1 p1 and §2023:8.4.3.1.1 are the same rules. Fails
      *> if a qualified, subscripted or reference modified identifier
      *> does not name its own item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
           05 FLD PIC X(5) VALUE "ALPHA".
       01 GRP-B.
           05 FLD PIC X(5) VALUE "BRAVO".
       01 TBL.
           05 ELEM PIC X(3) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ONE" TO ELEM (1)
           MOVE "TWO" TO ELEM (2)
           MOVE "SIX" TO ELEM (3)
           DISPLAY FLD OF GRP-A
           DISPLAY FLD IN GRP-B
           DISPLAY ELEM (2)
           DISPLAY FLD OF GRP-B (2:3)
           STOP RUN.
