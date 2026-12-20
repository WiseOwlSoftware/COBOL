      *>--- conformance-case
      *> id: 2002-FMT-15_81_1
      *> rules: [2002-FMT-15.81.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.81.1 (YEAR-TO-YYYY function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. YTY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-YEAR PIC 9(4).
       01  W-YEAR-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION YEAR-TO-YYYY (5 50 2002) TO W-YEAR
           MOVE W-YEAR TO W-YEAR-E
           DISPLAY W-YEAR-E
           MOVE FUNCTION YEAR-TO-YYYY (95 50 2002) TO W-YEAR
           MOVE W-YEAR TO W-YEAR-E
           DISPLAY W-YEAR-E
           STOP RUN.
