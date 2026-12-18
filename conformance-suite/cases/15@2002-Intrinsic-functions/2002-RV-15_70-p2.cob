      *>--- conformance-case
      *> id: 2002-RV-15_70-p2
      *> rules: [2002-RV-15.70-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.70 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC 9V99.
       01 E1 PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 = FUNCTION SQRT(2.25) + 1
           MOVE R1 TO E1
           DISPLAY E1
           COMPUTE R1 = FUNCTION REM(7.5 2) + 1
           MOVE R1 TO E1
           DISPLAY E1
           STOP RUN.
