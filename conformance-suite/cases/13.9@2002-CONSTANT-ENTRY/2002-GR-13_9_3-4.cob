      *>--- conformance-case
      *> id: 2002-GR-13_9_3-4
      *> rules: [2002-GR-13.9.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.3 GR4 (Constant entry). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTEXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C-VAL CONSTANT AS 2 + 3 * 4.
       01 N PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE C-VAL TO N
           MOVE N TO N-E
           DISPLAY N-E
           COMPUTE N = C-VAL + 1
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
