      *>--- conformance-case
      *> id: SR-13_10_3-5
      *> rules: [SR-13.10.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR5 (Constant entry). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTDEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-BASE CONSTANT AS 5.
       01  C-NEXT CONSTANT AS C-BASE + 3.
       01  C-TOP  CONSTANT AS C-NEXT * 2.
       01  W-NUM  PIC 99.
       PROCEDURE DIVISION.
           MOVE C-NEXT TO W-NUM
           DISPLAY W-NUM
           MOVE C-TOP TO W-NUM
           DISPLAY W-NUM
           STOP RUN.
