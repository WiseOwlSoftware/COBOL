      *>--- conformance-case
      *> id: GR-7_2_3_4-8
      *> rules: [GR-7.2.3.4-8]
      *> accept: {from: 2023}
      *> files: [TEXTA.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.3.4 GR8 (COPY statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY TEXTA REPLACING ==VALUE "ALPHA"== BY ==VALUE "BETA"==
           LEADING ==XX== BY ==YY==.
       PROCEDURE DIVISION.
           DISPLAY "[" WS-VAL "]".
           DISPLAY YY-NUM.
           STOP RUN.
