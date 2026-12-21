      *>--- conformance-case
      *> id: SR-8_3_5-9
      *> rules: [SR-8.3.5-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.3.5 SR9 (Lexical elements). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEPSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01 X PIC X(4).
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH( " AB" ) TO N.
           MOVE N TO N-E
           DISPLAY N-E.
           MOVE " AB" TO X.
           DISPLAY "[" X "]".
           DISPLAY "[", " AB", "]".
           STOP RUN.
