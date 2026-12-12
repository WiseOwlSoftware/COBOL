      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-RV-A_2_29_4-2
      *> rules: [1989-RV-A.2.29.4-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.29.4 RV2 (THE NUMVAL FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMV18.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-NUM PIC 9(18).
       01  W-NUM-E PIC ZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-NUM = FUNCTION NUMVAL("123456789012345678").
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E.
           EXIT PROGRAM.
       END PROGRAM NUMV18.
