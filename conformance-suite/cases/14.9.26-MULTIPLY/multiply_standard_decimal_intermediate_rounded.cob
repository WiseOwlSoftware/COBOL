*>--- conformance-case
*> id: multiply_standard_decimal_intermediate_rounded
*> rules: [GR-14.9.26.4-3, 2014-GR-14.9.25.3-3, GR-14.7.7-4, 2014-GR-14.7.6-4,
*>    GR-14.7.7-3]
*> accept: {from: 2014}
*> requires: [A.3-3]
*> source-format: free
*>---
*> 14.9.26.4 GR3: under standard-decimal arithmetic the product equals the result of (multiplier * multiplicand), a
*> standard-decimal intermediate of 34 digits. (1 - 10**-18) * (1 + 10**-18) = 1 - 10**-36, 36 nines: the intermediate
*> is 1 (11.9.10 default INTERMEDIATE ROUNDING, nearest), so the truncating store gives 1.000; an exact product
*> would give 0.999. Format 1 (the receiver is the multiplicand) and format 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. MULSDI.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9V9(18) VALUE .999999999999999999.
01 B PIC 9V9(18) VALUE 1.000000000000000001.
01 E PIC 9.999.
01 F PIC 9.999.
PROCEDURE DIVISION.
    MULTIPLY A BY B GIVING E
    MULTIPLY A BY B
    MOVE B TO F
    DISPLAY E " " F
    STOP RUN.
