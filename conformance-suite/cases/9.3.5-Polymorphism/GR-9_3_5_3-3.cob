      *>--- conformance-case
      *> id: GR-9_3_5_3-3
      *> rules: [GR-9.3.5.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.3.5.3 GR3 (Polymorphism). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPCOMMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4)V99 VALUE 1234,56.
       01 WS-ED  PIC 9.999,99.
       PROCEDURE DIVISION.
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           COMPUTE WS-NUM = WS-NUM + 0,5
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
