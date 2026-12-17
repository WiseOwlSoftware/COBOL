      *>--- conformance-case
      *> id: 2002-FMT-8_4_1_1_1
      *> rules: [2002-FMT-8.4.1.1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1.1 (Qualification). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 FLD PIC X(3) VALUE "AAA".
       01 GRP-B.
          05 FLD PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FLD IN GRP-A.
           DISPLAY FLD OF GRP-B.
           STOP RUN.
