      *>--- conformance-case
      *> id: 2002-GR-7_1_1_4-2
      *> rules: [2002-GR-7.1.1.4-2, 2014-SR-7.2.2.2-7,
      *>    2014-GR-7.2.1.4-2]
      *> accept: [2002, 2014]
      *> files: [LITS.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.1.4 GR2 (Text manipulation elements). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TXTLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY LITS REPLACING =="HELLO"== BY =="WORLD"==
                           ==HI== BY ==YO==.
       PROCEDURE DIVISION.
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
