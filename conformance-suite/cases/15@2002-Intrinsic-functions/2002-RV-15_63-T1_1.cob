      *>--- conformance-case
      *> id: 2002-RV-15_63-T1_1
      *> rules: [2002-RV-15.63-T1.1, 2014-RV-15.6-T22.75,
      *>    2014-RV-15.81-T1.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.63 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A        PIC 9(4) VALUE 7.
       01  W-B        PIC 9(4) VALUE 8.
       01  R1         PIC 9(4).
       01  R2         PIC 9(4).
       01  R3         PIC 9(4).
       01  R1-E PIC ZZZ9.
       01  R2-E PIC ZZZ9.
       01  R3-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 = FUNCTION MOD (FUNCTION SUM (W-A W-B) 4)
           COMPUTE R2 = FUNCTION FACTORIAL (FUNCTION MAX (2 3))
           COMPUTE R3 = FUNCTION MOD (FUNCTION MIN (W-B 11) 5)
           MOVE R1 TO R1-E
           DISPLAY R1-E
           MOVE R2 TO R2-E
           DISPLAY R2-E
           MOVE R3 TO R3-E
           DISPLAY R3-E
           STOP RUN.
