      *>--- conformance-case
      *> id: 2002-RV-15_47-T1_5
      *> rules: [2002-RV-15.47-T1.5, 2014-RV-15.55.3-1,
      *>    2014-RV-15.55-T1.5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47 Table 1 row 5 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(3) VALUE N"ABC".
       01 N2 PIC N(3) VALUE N"ABD".
       01 A  PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF(FUNCTION MAX(N1 N2)) TO A
           IF A = "ABD"
               DISPLAY "NATIONAL MAX OK"
           ELSE
               DISPLAY "NATIONAL MAX BAD"
           END-IF
           STOP RUN.
