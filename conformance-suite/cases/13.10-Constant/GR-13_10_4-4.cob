      *>--- conformance-case
      *> id: GR-13_10_4-4
      *> rules: [GR-13.10.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.4 GR4 (Constant entry). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTEXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C1 CONSTANT AS 2 + 3 * 4.
       01 C2 CONSTANT AS (2 + 3) * 4.
       01 C3 CONSTANT AS 10 - 2 - 3.
       01 W1 PIC 99.
       01 W2 PIC 99.
       01 W3 PIC 99.
       PROCEDURE DIVISION.
           MOVE C1 TO W1
           MOVE C2 TO W2
           MOVE C3 TO W3
           DISPLAY W1
           DISPLAY W2
           DISPLAY W3
           STOP RUN.
