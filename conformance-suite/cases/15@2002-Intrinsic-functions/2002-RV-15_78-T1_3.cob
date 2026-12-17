      *>--- conformance-case
      *> id: 2002-RV-15_78-T1_3
      *> rules: [2002-RV-15.78-T1.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.78 Table 1 row 3 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-L PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE W-L = FUNCTION LENGTH(FUNCTION MAX(N"AB" N"CD"))
           IF W-L = 2
               DISPLAY "MAX NATIONAL OK"
           ELSE
               DISPLAY "MAX NATIONAL BAD"
           END-IF
           STOP RUN.
