      *>--- conformance-case
      *> id: 2002-RV-15_46-T1_1
      *> rules: [2002-RV-15.46-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.46 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1546.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT   PIC X(6) VALUE " 12.5 ".
       01 WS-RESULT PIC 99.9.
       PROCEDURE DIVISION.
           COMPUTE WS-RESULT = FUNCTION NUMVAL(WS-TEXT) + 1
           DISPLAY WS-RESULT
           STOP RUN.
