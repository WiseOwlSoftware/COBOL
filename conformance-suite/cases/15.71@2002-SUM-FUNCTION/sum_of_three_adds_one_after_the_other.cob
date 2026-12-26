*>--- conformance-case
*> id: sum_of_three_adds_one_after_the_other
*> rules: [2002-RV-15.71.3-1, 2014-RV-15.81.3-1]
*> accept: [2002, 2014]
*> requires: [arithmetic-standard-2002]
*> source-format: free
*>---
*> §2002:15.71.3 RV1 c) (§2014:15.81.3 RV1): the value of SUM is that of the expression argument-1 (1) + argument-1 (2) +
*> ... + argument-1 (n), and under standard arithmetic the result of each addition is "the exact sum truncated to 32
*> significant digits" (§2002:8.8.1.3.2, §2014:8.8.1.3.2). B * 10 is 10 ** 31, of 32 digits.
*> GREAT FIRST: (10 ** 31 + 0.5) + 0.5: each 0.5 is a 33rd digit and is cut off, so 10 ** 31, less 10 ** 31: 0.
*> GREAT LAST: (0.5 + 0.5) + 10 ** 31 is 10 ** 31 + 1, of 32 digits, less 10 ** 31: 1.
*> Fails if the arguments are added exactly and the sum is cut once (1 and 1), or from the last to the first (1 and 0).
IDENTIFICATION DIVISION.
PROGRAM-ID. SUMSTEPS.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 9(31) VALUE 1000000000000000000000000000000.
01 D PIC S9(3).
01 E PIC -ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE D = FUNCTION SUM (B * 10, 0.5, 0.5) - B * 10
    MOVE D TO E
    DISPLAY "GREAT FIRST " E
    COMPUTE D = FUNCTION SUM (0.5, 0.5, B * 10) - B * 10
    MOVE D TO E
    DISPLAY "GREAT LAST  " E
    STOP RUN.
END PROGRAM SUMSTEPS.
