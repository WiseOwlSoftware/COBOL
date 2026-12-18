      *>--- conformance-case
      *> id: 2002-RV-15_67-p2
      *> rules: [2002-RV-15.67-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.67 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC 9V9.
       01 R2 PIC 9(2).
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION REM(11.5 4) * 1
           COMPUTE R2 = FUNCTION REM(11 4) * 2
           DISPLAY R1
           DISPLAY R2
           STOP RUN.
