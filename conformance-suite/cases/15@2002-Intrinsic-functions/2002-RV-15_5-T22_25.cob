      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_25
      *> rules: [2002-RV-15.5-T22.25]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 25 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPTEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-RES  PIC 9(3).
       01  W-ONE  PIC 9.
       01  W-RES-E PIC ZZ9.
       01  W-ONE-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-RES ROUNDED = FUNCTION EXP10(2)
           MOVE W-RES TO W-RES-E
           DISPLAY W-RES-E
           COMPUTE W-ONE ROUNDED = FUNCTION EXP10(0)
           MOVE W-ONE TO W-ONE-E
           DISPLAY W-ONE-E
           STOP RUN.
