      *>--- conformance-case
      *> id: 2002-RV-15_20-p2
      *> rules: [2002-RV-15.20-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
           MOVE "ABCDEFGHI" TO TBL
           COMPUTE W-7 = FUNCTION DAY-TO-YYYYDDD (85032 50 2000)
           DISPLAY W-7
           COMPUTE W-8 = FUNCTION DATE-TO-YYYYMMDD (850315 50 2000)
           DISPLAY W-8
           COMPUTE W-8 = FUNCTION DATE-OF-INTEGER (1)
           DISPLAY W-8
           COMPUTE W-7 = FUNCTION DAY-OF-INTEGER (1)
           DISPLAY W-7
           COMPUTE W-4 = FUNCTION MOD
               (FUNCTION DAY-TO-YYYYDDD (85032 50 2000) 1000)
           DISPLAY W-4
           DISPLAY ELT (FUNCTION MOD
               (FUNCTION DAY-TO-YYYYDDD (85003 50 2000) 1000))
           STOP RUN.
