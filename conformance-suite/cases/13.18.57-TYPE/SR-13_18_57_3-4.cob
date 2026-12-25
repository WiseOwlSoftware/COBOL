      *>--- conformance-case
      *> id: SR-13_18_57_3-4
      *> rules: [SR-13.18.57.3-4, 2014-SR-13.18.57.2-4, GR-8.5.3.3-p1,
      *>    2014-GR-8.5.3.2-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR4 (TYPE clause). An output test: the program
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
       01 OTHER-ITEM PIC X(6) VALUE "ABCDEF".
       01  PX-E1 PIC ZZ9.
       01  PY-E1 PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 12 TO PX OF P1
           MOVE 34 TO PY OF P1
           MOVE P1 TO P2
           MOVE PX OF P2 TO PX-E1
           DISPLAY PX-E1
           MOVE PY OF P2 TO PY-E1
           DISPLAY PY-E1
           DISPLAY OTHER-ITEM
           STOP RUN.
