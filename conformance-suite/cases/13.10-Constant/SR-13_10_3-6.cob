      *>--- conformance-case
      *> id: SR-13_10_3-6
      *> rules: [SR-13.10.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR6 (Constant entry). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MY-TEXT CONSTANT AS "HELLO".
       01 MY-NUM CONSTANT AS 7.
       01 MY-SUM CONSTANT AS 3 + 4 * 2.
       01 D-NUM PIC 99.
       PROCEDURE DIVISION.
           DISPLAY MY-TEXT
           MOVE MY-SUM TO D-NUM
           DISPLAY D-NUM
           MOVE MY-NUM TO D-NUM
           DISPLAY D-NUM
           STOP RUN.
