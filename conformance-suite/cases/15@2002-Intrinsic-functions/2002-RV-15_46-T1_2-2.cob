      *>--- conformance-case
      *> id: 2002-RV-15_46-T1_2-2
      *> rules: [2002-RV-15.46-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.46 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LATYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           GO TO P1 P2 DEPENDING ON FUNCTION LOWEST-ALGEBRAIC(A).
           DISPLAY "FELL THROUGH".
           STOP RUN.
       P1.
           DISPLAY "P1".
           STOP RUN.
       P2.
           DISPLAY "P2".
           STOP RUN.
