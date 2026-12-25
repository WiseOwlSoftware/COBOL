      *>--- conformance-case
      *> id: GR-13_10_4-5
      *> rules: [GR-13.10.4-5, SR-8.10-T1.16, 2014-GR-13.10.3-5,
      *>    2014-SR-8.10-T1.10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.10.4 GR5 (Constant entry). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYTELEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N       PIC 9 VALUE 2.
       01  G.
           05  E   PIC X(3) OCCURS 1 TO 5 DEPENDING ON N.
       01  W       PIC X(7).
       01  CG      CONSTANT AS BYTE-LENGTH OF G.
       01  CW      CONSTANT AS BYTE-LENGTH OF W.
       01  D       PIC 99.
       01  D-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE CG TO D
           MOVE D TO D-E
           DISPLAY D-E
           MOVE CW TO D
           MOVE D TO D-E
           DISPLAY D-E
           COMPUTE D = CG + CW
           MOVE D TO D-E
           DISPLAY D-E
           STOP RUN.
