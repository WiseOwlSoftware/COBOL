      *>--- conformance-case
      *> id: SR-13_18_57_3-6
      *> rules: [SR-13.18.57.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.57.3 SR6 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 POINT-T TYPEDEF STRONG.
          05 PX PIC 9(3).
          05 PY PIC 9(3).
       01 P1 TYPE POINT-T.
       01 P2 TYPE POINT-T.
       01  PX-E1 PIC ZZ9.
       01  PY-E1 PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 12 TO PX OF P1
           MOVE 345 TO PY OF P1
           MOVE P1 TO P2
           MOVE PX OF P2 TO PX-E1
           DISPLAY PX-E1
           MOVE PY OF P2 TO PY-E1
           DISPLAY PY-E1
           STOP RUN.
