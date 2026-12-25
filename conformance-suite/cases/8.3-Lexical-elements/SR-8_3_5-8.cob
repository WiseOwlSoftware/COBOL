      *>--- conformance-case
      *> id: SR-8_3_5-8
      *> rules: [SR-8.3.5-8, 2014-SR-8.3.2-8, 2002-SR-8.3.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.5 SR8 (Lexical elements). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEPSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 .
       01 W PIC X(3) VALUE "AB " .
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH ( "AB " ) TO N .
           MOVE N TO N-E
           DISPLAY N-E .
           DISPLAY "[" "AB " "]" .
           DISPLAY "[" W "]" .
           STOP RUN .
