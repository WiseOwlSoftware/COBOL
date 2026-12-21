      *>--- conformance-case
      *> id: 2002-RV-15_33-T1_2-2
      *> rules: [2002-RV-15.33-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.33 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC S9.
       01 N PIC 99 VALUE 0.
       01 NE PIC Z9.
       PROCEDURE DIVISION.
           PERFORM FUNCTION HIGHEST-ALGEBRAIC (S) TIMES
              ADD 1 TO N
           END-PERFORM
           MOVE N TO NE
           DISPLAY NE
           STOP RUN.
