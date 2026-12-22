      *>--- conformance-case
      *> id: GR-13_10_4-6
      *> rules: [GR-13.10.4-6, 2014-GR-13.10.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.10.4 GR6 (Constant entry). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 CNT  PIC 9 VALUE 2.
          05 ITM  PIC X(3) OCCURS 1 TO 5 TIMES DEPENDING ON CNT.
       01 FLD     PIC X(7).
       01 C-GRP   CONSTANT AS LENGTH OF GRP.
       01 C-FLD   CONSTANT AS LENGTH OF FLD.
       01 N1      PIC 99.
       01 N2      PIC 99.
       01 N3      PIC 99.
       01  N1-E PIC Z9.
       01  N2-E PIC Z9.
       01  N3-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE C-GRP TO N1
           MOVE N1 TO N1-E
           DISPLAY N1-E
           MOVE C-FLD TO N2
           MOVE N2 TO N2-E
           DISPLAY N2-E
           COMPUTE N3 = C-GRP + C-FLD
           MOVE N3 TO N3-E
           DISPLAY N3-E
           STOP RUN.
