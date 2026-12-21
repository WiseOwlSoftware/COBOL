      *>--- conformance-case
      *> id: GR-8_4_3_3_4-4
      *> rules: [GR-8.4.3.3.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.3.4 GR4 (Reference-modification). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMODSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 N PIC S9(3) SIGN IS LEADING SEPARATE VALUE -123.
          05 M PIC S9(3) SIGN IS TRAILING SEPARATE VALUE 45.
       PROCEDURE DIVISION.
           DISPLAY N(1:1)
           DISPLAY N(2:3)
           DISPLAY M(1:3)
           DISPLAY M(4:1)
           DISPLAY N(1:2) M(3:2)
           STOP RUN.
