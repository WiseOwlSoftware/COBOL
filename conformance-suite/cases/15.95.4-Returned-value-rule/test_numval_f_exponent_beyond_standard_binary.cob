*>--- conformance-case
*> id: test_numval_f_exponent_beyond_standard_binary
*> rules: [RV-15.95.4-1, 2014-RV-15.88.3-1]
*> accept: {from: 2014}
*> requires: [A.3-2]
*> source-format: free
*>---
*> TEST-NUMVAL-F under standard-binary arithmetic (§2023:15.95.4 RV1b items
*> 5 and 6; §2014:15.88.3 RV1b, NOTES 5 and 6). "the exponent in the argument
*> contains more than four significant digits": the position of its fifth
*> digit, the eighth character of 1E+12345. "the magnitude of the numeric
*> value in the argument exceeds the capacity of the standard intermediate
*> data item used for that mode of arithmetic": the position of the first
*> digit of the exponent, the fourth character of 1E+6000 and the sixth of
*> 1.5E+6000. That item is a binary128 (§2023:8.8.1.4.1), whose range ends
*> near 1.19E+4932, so 1E+99 and 1E+4000 are correct.
*> Fails if either rule is applied to standard-decimal arithmetic alone, or
*> if the capacity of the standard-decimal item, whose exponents end at
*> 6144, is used here, or if the exponent alone is compared: 1.18E+4932 is
*> a value of the item and 1.2E+4932 is not.
IDENTIFICATION DIVISION.
PROGRAM-ID. TNVFEXB.
OPTIONS.
    ARITHMETIC IS STANDARD-BINARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P PIC 99.
01 X REDEFINES P PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION TEST-NUMVAL-F("1E+99") TO P DISPLAY X
    MOVE FUNCTION TEST-NUMVAL-F("1E+4000") TO P DISPLAY X
    MOVE FUNCTION TEST-NUMVAL-F("1E+12345") TO P DISPLAY X
    MOVE FUNCTION TEST-NUMVAL-F("1E+6000") TO P DISPLAY X
    MOVE FUNCTION TEST-NUMVAL-F("1.5E+6000") TO P DISPLAY X
    MOVE FUNCTION TEST-NUMVAL-F("1.18E+4932") TO P DISPLAY X
    MOVE FUNCTION TEST-NUMVAL-F("1.2E+4932") TO P DISPLAY X
    STOP RUN.
