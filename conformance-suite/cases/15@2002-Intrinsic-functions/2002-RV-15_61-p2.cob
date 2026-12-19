      *>--- conformance-case
      *> id: 2002-RV-15_61-p2
      *> rules: [2002-RV-15.61-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.61 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC 9(3).
       01 R2 PIC 9(3).
       01 R3 PIC 9(3).
       01 R4 PIC 9(3).
       01 R5 PIC 9(3).
       01  R1-E PIC ZZ9.
       01  R2-E PIC ZZ9.
       01  R3-E PIC ZZ9.
       01  R4-E PIC ZZ9.
       01  R5-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION INTEGER (FUNCTION PI * 100)
           COMPUTE R2 = FUNCTION MEAN (1 2 6) + 10
           COMPUTE R3 = FUNCTION REM (11 4) * 2
           COMPUTE R4 = FUNCTION RANGE (2 9) + FUNCTION MEDIAN (5 1 3)
           COMPUTE R5 = FUNCTION MIDRANGE (4 10) * 3
           MOVE R1 TO R1-E
           DISPLAY R1-E
           MOVE R2 TO R2-E
           DISPLAY R2-E
           MOVE R3 TO R3-E
           DISPLAY R3-E
           MOVE R4 TO R4-E
           DISPLAY R4-E
           MOVE R5 TO R5-E
           DISPLAY R5-E
           STOP RUN.
