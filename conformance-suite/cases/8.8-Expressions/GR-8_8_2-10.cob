      *>--- conformance-case
      *> id: GR-8_8_2-10
      *> rules: [GR-8.8.2-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.2 GR10 (Expressions). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * BOOLEAN OPERATION RESULT LENGTH
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG-B    PIC 1(4) VALUE B"1111".
       01 SMALL-B  PIC 1(2) VALUE B"11".
       01 RES-B    PIC 1(6) VALUE B"000000".
       PROCEDURE DIVISION.
           COMPUTE RES-B = BIG-B B-OR SMALL-B
           DISPLAY RES-B
           COMPUTE RES-B = SMALL-B B-OR SMALL-B
           DISPLAY RES-B
           STOP RUN.
