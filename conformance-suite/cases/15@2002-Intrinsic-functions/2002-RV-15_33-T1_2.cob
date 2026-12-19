      *>--- conformance-case
      *> id: 2002-RV-15_33-T1_2
      *> rules: [2002-RV-15.33-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.33 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HIALG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC S999 VALUE 0.
       01 W-H PIC 999.
       01 W-R PIC 9.
       01  W-H-E PIC ZZ9.
       01  W-R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE W-H = FUNCTION HIGHEST-ALGEBRAIC(W-X)
           COMPUTE W-R =
               FUNCTION MOD(FUNCTION HIGHEST-ALGEBRAIC(W-X) 10)
           MOVE W-H TO W-H-E
           DISPLAY W-H-E
           MOVE W-R TO W-R-E
           DISPLAY W-R-E
           STOP RUN.
