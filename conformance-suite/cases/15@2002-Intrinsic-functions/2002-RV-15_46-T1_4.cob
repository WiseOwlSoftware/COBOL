      *>--- conformance-case
      *> id: 2002-RV-15_46-T1_4
      *> rules: [2002-RV-15.46-T1.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.46 Table 1 row 4 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V99.
       01 E PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MAX(1.5 2.5 0.25)
           MOVE R TO E
           DISPLAY E
           COMPUTE R = FUNCTION MAX(1 0.75 1.25) + 0.5
           MOVE R TO E
           DISPLAY E
           STOP RUN.
