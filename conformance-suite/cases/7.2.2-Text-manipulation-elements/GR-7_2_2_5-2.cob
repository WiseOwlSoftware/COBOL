      *>--- conformance-case
      *> id: GR-7_2_2_5-2
      *> rules: [GR-7.2.2.5-2, GR-7.2.2.3-p2, GR-7.2.2.5-p1,
      *>    2014-GR-7.2.1.4-2, 2014-GR-7.2.1.4-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.2.2.5 GR2 (Text manipulation elements). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWLIT.
       PROCEDURE DIVISION.
           REPLACE =="HELLO WORLD"== BY =="BYE"==.
       MAIN-PARA.
           DISPLAY "HELLO WORLD"
           DISPLAY "HELLO"
           DISPLAY "WORLD"
           STOP RUN.
