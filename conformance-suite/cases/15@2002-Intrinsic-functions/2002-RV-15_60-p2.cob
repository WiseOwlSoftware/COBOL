      *>--- conformance-case
      *> id: 2002-RV-15_60-p2
      *> rules: [2002-RV-15.64-p2, 2002-RV-15.64.3-1, 2014-RV-15.72.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> REM is a numeric operand (§2002:15.64 p2) of the value 11 - 4
      *> * INTEGER-PART (11 / 4), which is 3 (§2002:15.64.3 RV1). The
      *> quotient, 2, gives 3 and no second line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REMTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES PIC 99.
       01  RES-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE RES = FUNCTION REM (11 4) + 1
           MOVE RES TO RES-E
           DISPLAY RES-E
           IF FUNCTION REM (11 4) = 3
               DISPLAY "NUMERIC"
           END-IF
           STOP RUN.
