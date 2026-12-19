      *>--- conformance-case
      *> id: AR-15_71_3-2
      *> rules: [AR-15.71.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.71.3 AR2 (ORD-MAX function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMAXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9.
       01  WS-R-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD-MAX(3 7 5) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE FUNCTION ORD-MAX(4 9 9 1) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE FUNCTION ORD-MAX("Q") TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
