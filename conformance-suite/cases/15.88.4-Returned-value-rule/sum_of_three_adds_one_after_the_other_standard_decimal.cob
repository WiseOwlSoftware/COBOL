*>--- conformance-case
*> id: sum_of_three_adds_one_after_the_other_standard_decimal
*> rules: [2014-RV-15.81.3-1, RV-15.88.4-1]
*> accept: {from: 2014}
*> requires: [A.3-3]
*> source-format: free
*>---
*> §2023:15.88.4 RV1 c) (§2014:15.81.3 RV1): the value of SUM is that of the expression argument-1 (1) + argument-1 (2) +
*> ... + argument-1 (n), and under standard-decimal arithmetic each result is in a standard-decimal intermediate data
*> item, of 34 digits, rounded to the nearest value (§2023:11.9.11.2 GR3, §2014:11.9.9.2 GR4). B * 1000 is 10 ** 33.
*> GREAT FIRST: (10 ** 33 + 0.4) + 0.4: each 0.4 is a 35th digit and is rounded away, so 10 ** 33, less 10 ** 33: 0.
*> GREAT LAST: (0.4 + 0.4) + 10 ** 33 is 10 ** 33 + 0.8, rounded to 10 ** 33 + 1, less 10 ** 33: 1.
*> Fails if the arguments are added exactly and the sum is rounded once (1 and 1), or from the last to the first (1, 0).
IDENTIFICATION DIVISION.
PROGRAM-ID. SUMSTEPD.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 9(31) VALUE 1000000000000000000000000000000.
01 D PIC S9(3).
01 E PIC -ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE D = FUNCTION SUM (B * 1000, 0.4, 0.4) - B * 1000
    MOVE D TO E
    DISPLAY "GREAT FIRST " E
    COMPUTE D = FUNCTION SUM (0.4, 0.4, B * 1000) - B * 1000
    MOVE D TO E
    DISPLAY "GREAT LAST  " E
    STOP RUN.
END PROGRAM SUMSTEPD.
