      *>--- conformance-case
      *> id: standard_decimal_in_expression_statement_and_sum
      *> rules: [GR-8.8.1.5.1-p1, 2014-GR-8.8.1.5-p1, GR-11.9.5.2-3,
      *>    2014-GR-11.9.4.2-4]
      *> accept: {from: 2014}
      *> requires: [A.3-3, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.5.1, §2014:8.8.1.5: standard-decimal arithmetic
      *> evaluates an arithmetic expression, an arithmetic statement
      *> and the SUM clause. Its results have 34 digits.
      *> EXPRESSION and SUM: 1 / 3 * 3 is 34 digits 9, so 1 less it
      *> is 10**-34, and times 10**34 it is 1. The sum is accumulated
      *> once for the detail.
      *> STATEMENT: 10**30 + 0.0004 has 35 digits and becomes 10**30,
      *> so the sum with -10**30 is 0.
      *> Exact arithmetic gives 0, 0 and 0.0004.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDWHERE.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "sdwhere.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  T PIC 9(31) VALUE 1000000000000000000000000000000.
       01  M PIC S9(31) VALUE -1000000000000000000000000000000.
       01  Z PIC V9(4) VALUE 0.0004.
       01  ONE PIC 9 VALUE 1.
       01  E PIC 9.9999.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DE-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  CF-F TYPE CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  CTR COLUMN 1 PIC 9V9(4)
                   SUM (ONE - ONE / 3 * 3) * T * 10000.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE E = (ONE - ONE / 3 * 3) * T * 10000
           DISPLAY "EXPRESSION " E
           ADD T Z M GIVING E
           DISPLAY "STATEMENT  " E
           OPEN OUTPUT PRT
           INITIATE R-1
           GENERATE DE-1
           MOVE CTR TO E
           DISPLAY "SUM        " E
           TERMINATE R-1
           CLOSE PRT
           STOP RUN.
