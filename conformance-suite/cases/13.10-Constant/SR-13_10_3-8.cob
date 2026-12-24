      *>--- conformance-case
      *> id: SR-13_10_3-8
      *> rules: [SR-13.10.3-8, GR-7.3.5-p1, 2014-FMT-13.5.1,
      *>    2014-SR-13.10.2-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR8 (Constant entry). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>DEFINE MYVAR AS 'HELLO'
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTFROM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GREETING CONSTANT FROM MYVAR.
       01  GREETING-E PIC X(5).
       PROCEDURE DIVISION.
           MOVE GREETING TO GREETING-E
           DISPLAY GREETING-E
           STOP RUN.
