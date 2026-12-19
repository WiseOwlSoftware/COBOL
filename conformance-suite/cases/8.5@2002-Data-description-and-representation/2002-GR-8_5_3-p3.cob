      *>--- conformance-case
      *> id: 2002-GR-8_5_3-p3
      *> rules: [2002-GR-8.5.3-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 p3 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: The test DISPLAYs PX OF P2 and PY OF P2, unedited
      *> numeric items whose device form 14.9.11.4 GR1 leaves to the
      *> implementor; MOVE each to an alphanumeric item first; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 POINT-T TYPEDEF STRONG.
          05 PX PIC 9(3).
          05 PY PIC 9(3).
       01 P1 TYPE POINT-T.
       01 P2 TYPE POINT-T.
       01 W-OUT PIC X(3).
       PROCEDURE DIVISION.
           MOVE 12 TO PX OF P1
           MOVE 345 TO PY OF P1
           MOVE ZERO TO PX OF P2
           MOVE ZERO TO PY OF P2
           MOVE P1 TO P2
           MOVE PX OF P2 TO W-OUT
           DISPLAY W-OUT
           MOVE PY OF P2 TO W-OUT
           DISPLAY W-OUT
           STOP RUN.
