      *>--- conformance-case
      *> id: AR-15_59_3-1
      *> rules: [AR-15.59.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.59.3 AR1 (MAX function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(2) VALUE 3.
       01 WS-B PIC 9(2) VALUE 17.
       01 WS-C PIC 9(2) VALUE 5.
       01 WS-N PIC 9(2).
       01 WS-X PIC X(3) VALUE "ABC".
       01 WS-Y PIC X(3) VALUE "ABD".
       01 WS-R PIC X(3).
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(WS-A WS-B WS-C) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE FUNCTION MAX(WS-X WS-Y) TO WS-R
           DISPLAY WS-R
           STOP RUN.
