      *>--- conformance-case
      *> id: RV-15_78_4-1
      *> rules: [RV-15.78.4-1, RV-15.6-T21.72, 2014-RV-15.6-T22.67,
      *>    RV-15.78.1-T1.2, 2014-RV-15.73.3-1, 2014-AR-15.73.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.78.4 RV1 (REVERSE function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ABCDE".
       01 WS-B PIC X(5).
       01 WS-N PIC 9.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION REVERSE(WS-A) TO WS-B
           DISPLAY WS-B
           DISPLAY "[" FUNCTION REVERSE("AB  ") "]"
           DISPLAY FUNCTION REVERSE("XY Z")
           MOVE FUNCTION LENGTH(FUNCTION REVERSE(WS-A)) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
