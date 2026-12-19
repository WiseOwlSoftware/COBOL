      *>--- conformance-case
      *> id: 2002-GR-8_5_3-p4-legal
      *> rules: [2002-GR-8.5.3-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 p4 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT-T TYPEDEF STRONG.
          05 PX PIC 99.
          05 PY PIC 99.
       01 P1 TYPE PT-T.
       01 P2 TYPE PT-T.
       01  PX-E1 PIC Z9.
       01  PY-E1 PIC Z9.
       PROCEDURE DIVISION.
           MOVE 12 TO PX OF P1
           MOVE 34 TO PY OF P1
           MOVE P1 TO P2
           MOVE PX OF P2 TO PX-E1
           MOVE PY OF P2 TO PY-E1
           DISPLAY PX-E1 " " PY-E1
           STOP RUN.
