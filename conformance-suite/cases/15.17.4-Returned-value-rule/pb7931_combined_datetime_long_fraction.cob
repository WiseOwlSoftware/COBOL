*>--- conformance-case
*> id: pb7931_combined_datetime_long_fraction
*> rules: [RV-15.17.4-1, RV-15.4.1-1, RV-15.4.1-p3]
*> accept: {from: 2014}
*> requires: [A.3-3]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7931 - COMBINED-DATETIME under STANDARD-DECIMAL arithmetic.
*> 15.17.4 RV1 (2014: 15.16.3 RV1): "The equivalent arithmetic expression
*> is as follows: argument-1 + (argument-2 / 100000)", and 15.4.1 RV1 makes
*> the value under a standard mode that expression's value.
*>
*>   S = 86399.99999999999999999999999999 (31 digits). S / 100000 is
*>   0.8639999999999999999999999999999, and with 150000 added the value has
*>   37 digits, so the 34-digit intermediate rounds it to 150000.864
*>   (8.8.1.5.2). A processor that carries S through a fixed-point form of
*>   fewer digits, or truncates, gives ...86399999.
*>   H = .5 with 31 fraction digits: 150000 + 0.000005. The result fits
*>   its receiver, so no size error condition exists.
*>   REL compares the function with its expression written out.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7931.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC 9(6) VALUE 150000.
01 S PIC 9(5)V9(26) VALUE 86399.99999999999999999999999999.
01 H PIC V9(31) VALUE 0.5.
01 G PIC 9(6).9(8).
01 L PIC 9(6).9(25).
PROCEDURE DIVISION.
MAIN.
    COMPUTE G = FUNCTION COMBINED-DATETIME(D S)
    DISPLAY "S " G
    MOVE FUNCTION COMBINED-DATETIME(D S) TO L
    DISPLAY "L " L
    COMPUTE G = FUNCTION COMBINED-DATETIME(D H)
        ON SIZE ERROR DISPLAY "H SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "H " G
    END-COMPUTE
    IF FUNCTION COMBINED-DATETIME(D S) = D + (S / 100000)
        DISPLAY "REL EQ"
    ELSE
        DISPLAY "REL NE"
    END-IF
    STOP RUN.
