      *>--- conformance-case
      *> id: SR-13_10_3-7
      *> rules: [SR-13.10.3-7, 2014-SR-13.10.2-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR7 (Constant entry). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTEXPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-ONE CONSTANT AS 2 + 3 * 4.
       01  C-TWO CONSTANT AS (2 + 3) * 4.
       01  C-THREE CONSTANT AS 10 - 2 - 3.
       01  WS-A PIC 99.
       01  WS-B PIC 99.
       01  WS-C PIC 99.
       01  WS-A-E PIC Z9.
       01  WS-B-E PIC Z9.
       01  WS-C-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE C-ONE TO WS-A
           MOVE C-TWO TO WS-B
           MOVE C-THREE TO WS-C
           MOVE WS-A TO WS-A-E
           DISPLAY WS-A-E
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           MOVE WS-C TO WS-C-E
           DISPLAY WS-C-E
           STOP RUN.
