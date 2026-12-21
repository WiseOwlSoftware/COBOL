      *>--- conformance-case
      *> id: 2002-RV-15_45-T1_3-2
      *> rules: [2002-RV-15.45-T1.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.45 Table 1 row 3 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:15.45 Table 1 row 3: a national argument gives a NATIONAL
      *> function. DISPLAY-OF requires argument-1 of class national
      *> (§2002:15.21.2 AR1), so it is accepted only if LOWER-CASE of a
      *> national argument is national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(5) USAGE NATIONAL VALUE N"ABCDE".
       01 X  PIC X(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF(FUNCTION LOWER-CASE(N1)) TO X
           DISPLAY X
           STOP RUN.
