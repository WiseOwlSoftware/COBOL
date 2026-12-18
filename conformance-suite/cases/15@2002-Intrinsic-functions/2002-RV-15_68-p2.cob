      *>--- conformance-case
      *> id: 2002-RV-15_68-p2
      *> rules: [2002-RV-15.68-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.68 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC S9(3)V99 SIGN LEADING SEPARATE.
       01 R2 PIC S9(3)V99 SIGN LEADING SEPARATE.
       01 R3 PIC S9(3)V99 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 ROUNDED = FUNCTION REM (17.5 5) * 2 + 0.25
           COMPUTE R2 ROUNDED = FUNCTION SQRT (6.25) + 1
           COMPUTE R3 ROUNDED = FUNCTION SIN (0) + 1.5
           DISPLAY R1
           DISPLAY R2
           DISPLAY R3
           IF FUNCTION RANDOM (7) < 1
              DISPLAY "RANDOM OK"
           ELSE
              DISPLAY "RANDOM BAD"
           END-IF
           STOP RUN.
