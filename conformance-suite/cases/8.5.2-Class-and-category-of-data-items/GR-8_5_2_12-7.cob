      *>--- conformance-case
      *> id: GR-8_5_2_12-7
      *> rules: [GR-8.5.2.12-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.12 GR7 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4).
       01 WS-E PIC ZZZ9.
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-N = FUNCTION MOD(17, 5) + 10
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE FUNCTION INTEGER(7.8) TO WS-E
           DISPLAY "[" WS-E "]"
           STOP RUN.
