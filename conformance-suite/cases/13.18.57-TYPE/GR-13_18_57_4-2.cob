      *>--- conformance-case
      *> id: GR-13_18_57_4-2
      *> rules: [GR-13.18.57.4-2, 2014-GR-13.18.57.3-2, GR-8.5.3.2-p1,
      *>    SR-8.3.2.2.25-p1, GR-8.3.2.2.30-p1,
      *>    2014-SR-8.3.1.1.1.24-p1, 2014-GR-8.3.1.1.1.29-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR2 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Fails if an item of the type lacks a subordinate item of it,
      *> or gives one another size.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPETEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 POINT-T TYPEDEF.
          05 PX PIC 9(2).
          05 PY PIC 9(2).
       01 REC.
          05 P1 TYPE POINT-T.
          05 P2 TYPE POINT-T.
       01  PX-E1 PIC Z9.
       01  PY-E1 PIC Z9.
       PROCEDURE DIVISION.
           MOVE 12 TO PX OF P1
           MOVE 34 TO PY OF P1
           MOVE 56 TO PX OF P2
           MOVE 78 TO PY OF P2
           MOVE PX OF P1 TO PX-E1
           DISPLAY PX-E1
           MOVE PY OF P2 TO PY-E1
           DISPLAY PY-E1
           DISPLAY P1
           DISPLAY P2
           DISPLAY REC
           STOP RUN.
