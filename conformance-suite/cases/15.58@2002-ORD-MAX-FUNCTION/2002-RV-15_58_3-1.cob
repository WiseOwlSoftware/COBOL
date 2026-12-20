      *>--- conformance-case
      *> id: 2002-RV-15_58_3-1
      *> rules: [2002-RV-15.58.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.58.3 RV1 (ORD-MAX function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-RESULT PIC 9.
       01  W-RESULT-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD-MAX (3 7 2) TO W-RESULT
           MOVE W-RESULT TO W-RESULT-E
           DISPLAY W-RESULT-E
           MOVE FUNCTION ORD-MAX (9 1 5) TO W-RESULT
           MOVE W-RESULT TO W-RESULT-E
           DISPLAY W-RESULT-E
           MOVE FUNCTION ORD-MAX (4 6 8) TO W-RESULT
           MOVE W-RESULT TO W-RESULT-E
           DISPLAY W-RESULT-E
           STOP RUN.
