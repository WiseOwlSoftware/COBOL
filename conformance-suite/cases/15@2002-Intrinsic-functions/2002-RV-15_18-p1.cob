      *>--- conformance-case
      *> id: 2002-RV-15_18-p1
      *> rules: [2002-RV-15.18-p1, 2014-RV-15.20-p1, RV-15.23.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.18 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-RES PIC 9(8).
       01  W-RES-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DATE-TO-YYYYMMDD (850315 50 2000) TO W-RES
           MOVE W-RES TO W-RES-E
           DISPLAY W-RES-E
           MOVE FUNCTION DATE-TO-YYYYMMDD (100101 50 2000) TO W-RES
           MOVE W-RES TO W-RES-E
           DISPLAY W-RES-E
           MOVE FUNCTION DATE-TO-YYYYMMDD (500704 50 2000) TO W-RES
           MOVE W-RES TO W-RES-E
           DISPLAY W-RES-E
           MOVE FUNCTION DATE-TO-YYYYMMDD (510704 50 2000) TO W-RES
           MOVE W-RES TO W-RES-E
           DISPLAY W-RES-E
           STOP RUN.
