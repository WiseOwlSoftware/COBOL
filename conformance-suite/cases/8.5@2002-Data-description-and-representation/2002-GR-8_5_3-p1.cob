      *>--- conformance-case
      *> id: 2002-GR-8_5_3-p1
      *> rules: [2002-GR-8.5.3-p1, 2014-GR-8.5.3-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 p1 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPDEMO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 POINT-T TYPEDEF.
          05 PX PIC 9(3).
          05 PY PIC X(2) JUSTIFIED RIGHT.
       01 P1 TYPE POINT-T.
       PROCEDURE DIVISION.
           MOVE 7 TO PX OF P1
           MOVE "A" TO PY OF P1
           DISPLAY P1
           DISPLAY PY OF P1
           STOP RUN.
