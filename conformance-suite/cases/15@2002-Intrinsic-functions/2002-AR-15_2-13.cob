      *>--- conformance-case
      *> id: 2002-AR-15_2-13
      *> rules: [2002-AR-15.2-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.2 AR13 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-NAME TYPEDEF PIC X(5).
       01 N PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH (T-NAME) TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
