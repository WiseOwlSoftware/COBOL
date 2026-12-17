      *>--- conformance-case
      *> id: 2002-FMT-7_1_2_1
      *> rules: [2002-FMT-7.1.2.1]
      *> accept: [2002]
      *> files: [CPYA.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.1 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPYA REPLACING LEADING ==XX== BY ==WS==.
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           STOP RUN.
