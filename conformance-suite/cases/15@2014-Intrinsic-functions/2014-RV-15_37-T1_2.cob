      *>--- conformance-case
      *> id: 2014-RV-15_37-T1_2
      *> rules: [2014-RV-15.37-T1.2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.37 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r36 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-RV-15.37-T1.2: a national format gives a national result,
      *> which DISPLAY-OF accepts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FTNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION DISPLAY-OF(
            FUNCTION FORMATTED-TIME(N"hh:mm:ss" 45296)) TO X
           DISPLAY "[" X "]"
           STOP RUN.
