      *>--- conformance-case
      *> id: GR-8_5_2_13-1
      *> rules: [GR-8.5.2.13-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.2.13 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMEDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC ZZ9.99.
       01 E2 PIC Z,ZZ9.
       01 E3 PIC -ZZ9.
       01 E4 PIC ZZ9.99.
       PROCEDURE DIVISION.
           MOVE 12.5 TO E1
           MOVE 1234 TO E2
           MOVE -5 TO E3
           MOVE 0.05 TO E4
           DISPLAY "[" E1 "]"
           DISPLAY "[" E2 "]"
           DISPLAY "[" E3 "]"
           DISPLAY "[" E4 "]"
           STOP RUN.
