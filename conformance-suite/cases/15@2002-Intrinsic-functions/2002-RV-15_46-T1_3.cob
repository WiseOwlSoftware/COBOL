      *>--- conformance-case
      *> id: 2002-RV-15_46-T1_3
      *> rules: [2002-RV-15.46-T1.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.46 Table 1 row 3 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 999V9.
       01 E PIC ZZ9.9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION NUMVAL(N" 12.5 ") + 1
           MOVE R TO E
           DISPLAY E
           STOP RUN.
