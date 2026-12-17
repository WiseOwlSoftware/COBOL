      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-9
      *> rules: [2002-GR-7.1.2.3-9]
      *> accept: [2002]
      *> files: [LIB.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR9 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY LIB REPLACING WS-A BY WS-B.
       PROCEDURE DIVISION.
           DISPLAY WS-B WS-AB.
           STOP RUN.
