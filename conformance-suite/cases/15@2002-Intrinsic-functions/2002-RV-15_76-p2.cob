      *>--- conformance-case
      *> id: 2002-RV-15_76-p2
      *> rules: [2002-RV-15.76-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.76 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSTINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(5) OCCURS 4 TIMES.
       PROCEDURE DIVISION.
           MOVE "VALID" TO E (1)
           MOVE "YEAR" TO E (2)
           MOVE "MONTH" TO E (3)
           MOVE "DAY" TO E (4)
           DISPLAY E (FUNCTION TEST-DATE-YYYYMMDD (20021301) + 1)
           STOP RUN.
