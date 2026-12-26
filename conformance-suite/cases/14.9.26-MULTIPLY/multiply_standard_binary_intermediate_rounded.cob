*>--- conformance-case
*> id: multiply_standard_binary_intermediate_rounded
*> rules: [GR-14.9.26.4-3, 2014-GR-14.9.25.3-3, 2014-GR-14.7.6-4,
*>    GR-14.7.7-4]
*> accept: {from: 2014}
*> requires: [A.3-2]
*> source-format: free
*>---
*> §2023:14.9.26.4 GR3 (§2014:14.9.25.3 GR3): under standard-binary arithmetic the product equals the result of
*> (multiplier * multiplicand). A standard-binary intermediate data item has "a maximum precision of 113 bits"
*> (§2023:8.8.1.4.2, §2014:8.8.1.4.1), and the operands and the product are rounded to it, to the nearest value
*> (§2023:11.9.10, §2014:11.9.9). Below 1 the last bit is 2**-113, about 9.6E-35.
*>   A * B  (1 - 1.0E-18) * (1 + 1.0E-18): the product of the rounded operands is nearer to 1 than to 1 - 2**-113, so it
*>          is 1. The exact product, 36 nines after the point, is stored as 0.999.
*>   C * D  (1 - 2.0E-18) * (1 + 2.0E-18): the rounded operands give 1 - 2**-113, stored as 0.999. Standard-decimal
*>          arithmetic, of 34 digits, gives 1.
*> Each product is formed in format 2 and in format 1. Fails if the statement is computed in native arithmetic or in
*> standard-decimal arithmetic.
IDENTIFICATION DIVISION.
PROGRAM-ID. MULSBI.
OPTIONS.
    ARITHMETIC IS STANDARD-BINARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9V9(18) VALUE .999999999999999999.
01 B PIC 9V9(18) VALUE 1.000000000000000001.
01 C PIC 9V9(18) VALUE .999999999999999998.
01 D PIC 9V9(18) VALUE 1.000000000000000002.
01 E PIC 9.999.
01 F PIC 9.999.
PROCEDURE DIVISION.
MAIN-P.
    MULTIPLY A BY B GIVING E
    MULTIPLY A BY B
    MOVE B TO F
    DISPLAY E " " F
    MULTIPLY C BY D GIVING E
    MULTIPLY C BY D
    MOVE D TO F
    DISPLAY E " " F
    STOP RUN.
