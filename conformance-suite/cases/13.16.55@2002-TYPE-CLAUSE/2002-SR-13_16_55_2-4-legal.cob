      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-4-legal
      *> rules: [2002-SR-13.16.55.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR4 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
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
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 12 TO PX OF P1
           MOVE 34 TO PY OF P1
           MOVE P1 TO P2
           DISPLAY PX OF P2
           DISPLAY PY OF P2
           STOP RUN.
