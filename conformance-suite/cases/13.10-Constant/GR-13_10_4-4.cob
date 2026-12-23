      *>--- conformance-case
      *> id: GR-13_10_4-4
      *> rules: [GR-13.10.4-4, 2014-GR-13.10.3-4]
      *> accept: {from: 2014}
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
       01  W1-E PIC Z9.
       01  W2-E PIC Z9.
       01  W3-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE C1 TO W1
           MOVE C2 TO W2
           MOVE C3 TO W3
           MOVE W1 TO W1-E
           DISPLAY W1-E
           MOVE W2 TO W2-E
           DISPLAY W2-E
           MOVE W3 TO W3-E
           DISPLAY W3-E
           STOP RUN.
