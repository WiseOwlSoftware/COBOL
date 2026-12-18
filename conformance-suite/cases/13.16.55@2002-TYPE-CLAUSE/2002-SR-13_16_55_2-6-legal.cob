      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-6-legal
      *> rules: [2002-SR-13.16.55.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR6 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPESTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 POINT-T TYPEDEF STRONG.
          05 PX PIC 9(3).
          05 PY PIC 9(3).
       01 SEG-T TYPEDEF STRONG.
          05 SP TYPE POINT-T.
          05 EP TYPE POINT-T.
       01 P1 TYPE POINT-T.
       01 S1 TYPE SEG-T.
       PROCEDURE DIVISION.
           MOVE 12 TO PX OF P1
           MOVE 34 TO PY OF P1
           MOVE 7 TO PX OF EP OF S1
           ADD PX OF P1 TO PX OF EP OF S1
           DISPLAY PX OF P1
           DISPLAY PY OF P1
           DISPLAY PX OF EP OF S1
           STOP RUN.
