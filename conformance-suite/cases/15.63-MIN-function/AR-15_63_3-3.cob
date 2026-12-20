      *>--- conformance-case
      *> id: AR-15_63_3-3
      *> rules: [AR-15.63.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.63.3 AR3 (MIN function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS ASC.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9.
       01 WS-X PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MIN("B" "A" "C")
           MOVE FUNCTION MIN(3 1 2) TO WS-N
           DISPLAY WS-N
           MOVE FUNCTION MIN("XYZ" "ABC" "MNO") TO WS-X
           DISPLAY WS-X
           STOP RUN.
