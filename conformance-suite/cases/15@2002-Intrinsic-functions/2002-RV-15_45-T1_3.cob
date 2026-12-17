      *>--- conformance-case
      *> id: 2002-RV-15_45-T1_3
      *> rules: [2002-RV-15.45-T1.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.45 Table 1 row 3 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(3) USAGE NATIONAL VALUE N"ABC".
       01 N2 PIC N(3) USAGE NATIONAL VALUE N"ABD".
       01 X  PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF(FUNCTION MAX(N1 N2)) TO X
           IF X = "ABD"
               DISPLAY "MAX NATIONAL OK"
           ELSE
               DISPLAY "MAX NATIONAL BAD"
           END-IF
           STOP RUN.
