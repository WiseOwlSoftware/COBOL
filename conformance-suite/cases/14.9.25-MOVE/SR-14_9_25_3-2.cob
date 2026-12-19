      *>--- conformance-case
      *> id: SR-14_9_25_3-2
      *> rules: [SR-14.9.25.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.25.3 SR2 (MOVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRMOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 POINT-T TYPEDEF STRONG.
          05 PX PIC 9(3).
          05 PY PIC 9(3).
       01 P1 TYPE POINT-T.
       01 P2 TYPE POINT-T.
       PROCEDURE DIVISION.
           MOVE 12 TO PX OF P1
           MOVE 34 TO PY OF P1
           MOVE 0 TO PX OF P2
           MOVE 0 TO PY OF P2
           MOVE P1 TO P2
           DISPLAY PX OF P2
           DISPLAY PY OF P2
           STOP RUN.
