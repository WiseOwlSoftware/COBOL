      *>--- conformance-case
      *> id: 2002-RV-15_20-p2
      *> rules: [2002-RV-15.20-p2, 2014-RV-15.6-T22.16,
      *>    2014-RV-15.22-p2, 2002-RV-15.5-T22.15]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.20 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-8     PIC 9(8).
       01  W-7     PIC 9(7).
       01  W-4     PIC 9(4).
       01  TBL.
           05  ELT PIC X OCCURS 9.
       01  W-7-E PIC ZZZZZZ9.
       01  W-8-E PIC ZZZZZZZ9.
       01  W-4-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE "ABCDEFGHI" TO TBL
           COMPUTE W-7 = FUNCTION DAY-TO-YYYYDDD (85032 50 2000)
           MOVE W-7 TO W-7-E
           DISPLAY W-7-E
           COMPUTE W-8 = FUNCTION DATE-TO-YYYYMMDD (850315 50 2000)
           MOVE W-8 TO W-8-E
           DISPLAY W-8-E
           COMPUTE W-8 = FUNCTION DATE-OF-INTEGER (1)
           MOVE W-8 TO W-8-E
           DISPLAY W-8-E
           COMPUTE W-7 = FUNCTION DAY-OF-INTEGER (1)
           MOVE W-7 TO W-7-E
           DISPLAY W-7-E
           COMPUTE W-4 = FUNCTION MOD
               (FUNCTION DAY-TO-YYYYDDD (85032 50 2000) 1000)
           MOVE W-4 TO W-4-E
           DISPLAY W-4-E
           DISPLAY ELT (FUNCTION MOD
               (FUNCTION DAY-TO-YYYYDDD (85003 50 2000) 1000))
           STOP RUN.
