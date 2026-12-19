      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-2-legal
      *> rules: [2002-SR-14.8.24.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR2 (MOVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STMOVE.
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
           MOVE 0 TO PX OF P2
           MOVE 0 TO PY OF P2
           MOVE P1 TO P2
           MOVE PX OF P2 TO PX-E1
           DISPLAY PX-E1
           MOVE PY OF P2 TO PY-E1
           DISPLAY PY-E1
           STOP RUN.
