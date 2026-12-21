      *>--- conformance-case
      *> id: 2002-RV-15_78-T1_2-2
      *> rules: [2002-RV-15.78-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.78 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UCTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(3) VALUE "ab1".
       01 NAT PIC N(5).
       01 OUT PIC X(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION NATIONAL-OF(FUNCTION UPPER-CASE(SRC)) TO NAT
           MOVE FUNCTION DISPLAY-OF(NAT) TO OUT
           DISPLAY "[" OUT "]"
           STOP RUN.
