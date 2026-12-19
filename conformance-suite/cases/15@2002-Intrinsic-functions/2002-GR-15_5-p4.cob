      *>--- conformance-case
      *> id: 2002-GR-15_5-p4
      *> rules: [2002-GR-15.5-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 p4 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTARGS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 3.
       01 WS-B PIC 9 VALUE 7.
       01 WS-R PIC 9.
       01 WS-S PIC X(7) VALUE "ABCDEFG".
       01  WS-R-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(WS-A WS-B) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE FUNCTION ABS(-4) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE FUNCTION INTEGER(WS-B) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           DISPLAY WS-S(FUNCTION MAX(WS-A WS-B):1)
           STOP RUN.
