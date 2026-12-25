      *>--- conformance-case
      *> id: 2002-SR-7_1_2_2-1
      *> rules: [2002-SR-7.1.2.2-1, 2014-SR-7.2.2.2-1,
      *>    2002-GR-7.1.2.3-6, 2014-GR-7.2.2.3-6]
      *> accept: [2002, 2014]
      *> files: [MSG.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR1 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COPYMID.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY COPY MSG. "B"
           END-DISPLAY
           STOP RUN.
