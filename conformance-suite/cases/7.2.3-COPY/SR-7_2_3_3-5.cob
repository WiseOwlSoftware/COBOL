      *>--- conformance-case
      *> id: SR-7_2_3_3-5
      *> rules: [SR-7.2.3.3-5, 2014-SR-7.2.2.2-5]
      *> accept: {from: 2014}
      *> files: [CPY5T.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.3.3 SR5 (COPY statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COPYLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "CPY5T".
       PROCEDURE DIVISION.
           DISPLAY WS-MSG
           DISPLAY WS-NUM
           STOP RUN.
