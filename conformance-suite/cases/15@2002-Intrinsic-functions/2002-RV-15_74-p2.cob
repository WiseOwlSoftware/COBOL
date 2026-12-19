      *>--- conformance-case
      *> id: 2002-RV-15_74-p2
      *> rules: [2002-RV-15.74-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.74 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TINT74.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LETTERS PIC X(5) VALUE "ABCDE".
       01 WS-N PIC 9.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20020230) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           DISPLAY WS-LETTERS (FUNCTION TEST-DATE-YYYYMMDD (20020230):1)
           MOVE FUNCTION TEST-DAY-YYYYDDD (2002366) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           DISPLAY WS-LETTERS (FUNCTION TEST-DAY-YYYYDDD (2002366):1)
           STOP RUN.
