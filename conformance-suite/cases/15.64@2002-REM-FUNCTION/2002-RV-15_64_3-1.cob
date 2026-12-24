      *>--- conformance-case
      *> id: 2002-RV-15_64_3-1
      *> rules: [2002-RV-15.64.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.64.3 RV1: argument-1 less argument-2 times the
      *> INTEGER-PART of their quotient. -11 / 5 has the integer part
      *> -2, so REM is -11 + 10 = -1, where MOD, which uses INTEGER,
      *> gives 4; 11 / -5 also has -2, so REM is 11 - 10 = 1, MOD -4.
      *> REM of 11 and 5 is 1, of 7.5 and 2 is 1.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REMSGN.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(5)V9(4).
       01 R-E PIC -(5)9.9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R ROUNDED = FUNCTION REM (-11, 5)
           MOVE R TO R-E
           DISPLAY "MINUS 11 BY 5 " R-E
           COMPUTE R ROUNDED = FUNCTION REM (11, -5)
           MOVE R TO R-E
           DISPLAY "11 BY MINUS 5 " R-E
           COMPUTE R ROUNDED = FUNCTION REM (11, 5)
           MOVE R TO R-E
           DISPLAY "11 BY 5       " R-E
           COMPUTE R ROUNDED = FUNCTION REM (7.5, 2)
           MOVE R TO R-E
           DISPLAY "7.5 BY 2      " R-E
           STOP RUN.
