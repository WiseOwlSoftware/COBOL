      *>--- conformance-case
      *> id: GR-7_2_3_4-3
      *> rules: [GR-7.2.3.4-3]
      *> accept: {from: 2023}
      *> files: [CPYREC.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.3.4 GR3 (COPY statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYDFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPYREC.
       PROCEDURE DIVISION.
           DISPLAY WS-MSG
           DISPLAY WS-NUM
           STOP RUN.
