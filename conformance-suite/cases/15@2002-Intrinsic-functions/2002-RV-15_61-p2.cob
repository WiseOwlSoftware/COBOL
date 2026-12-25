      *>--- conformance-case
      *> id: 2002-RV-15_61-p2
      *> rules: [2002-RV-15.49.3-1, 2002-RV-15.50.3-1,
      *>    2002-RV-15.63.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> Values of functions in arithmetic: MEDIAN of 5 1 3 is the
      *> middle one in order, 3 (§2002:15.49.3 RV1); RANGE of 2 9 is 9
      *> - 2 (§2002:15.63.3 RV1); MIDRANGE of 4 10 is (10 + 4) / 2
      *> (§2002:15.50.3 RV1). The middle one as written gives 8 on line
      *> 4, and the sum in place of its half 42 on line 5.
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
