*>--- conformance-case
*> id: mean_of_one_two_and_three_in_standard_decimal
*> rules: [RV-15.60.4-1, 2014-RV-15.56.3-1]
*> accept: {from: 2014}
*> requires: [A.3-3]
*> source-format: free
*>---
*> §2023:15.60.4 RV1 and §2014:15.56.3 RV1 give the equivalent arithmetic
*> expression of MEAN for one, two and n occurrences; under standard-decimal
*> arithmetic the value equals it (§2023:15.4.1): 7; (1 + 2) / 2 = 1.5;
*> (3 + 9 + 6) / 3 = 6; (0.1 + 0.2 + 0.3 + 0.4) / 4 = 0.25, and each of
*> these is compared without rounding.
*> Fails if the sum is divided by another number than that of the arguments.
IDENTIFICATION DIVISION.
PROGRAM-ID. MEANDEC.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION MEAN(7) = 7 DISPLAY "ONE" ELSE DISPLAY "ONE WRONG" END-IF
    IF FUNCTION MEAN(1 2) = 1.5 DISPLAY "TWO" ELSE DISPLAY "TWO WRONG" END-IF
    IF FUNCTION MEAN(3 9 6) = 6 DISPLAY "THREE" ELSE DISPLAY "THREE WRONG" END-IF
    IF FUNCTION MEAN(0.1 0.2 0.3 0.4) = 0.25 DISPLAY "FOUR" ELSE DISPLAY "FOUR WRONG" END-IF
    STOP RUN.
