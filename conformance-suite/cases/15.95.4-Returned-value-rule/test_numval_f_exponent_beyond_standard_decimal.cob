*>--- conformance-case
*> id: test_numval_f_exponent_beyond_standard_decimal
*> rules: [RV-15.95.4-1, 2014-RV-15.88.3-1]
*> accept: {from: 2014}
*> requires: [A.3-3]
*> source-format: free
*>---
*> TEST-NUMVAL-F under standard-decimal arithmetic (§2023:15.95.4 RV1b):
*> an exponent of more than four significant digits gives the position of
*> its fifth digit, the eighth character of 1E+12345; a value beyond the
*> capacity of a standard intermediate data item gives the position of
*> the first digit of the exponent, the fourth character of 1E+9999 and
*> the sixth of 1.5E+9999. The exponents of that data item end at 6144,
*> so 1E+99 is correct, and 1E+6000 too, whose four digits a compiler
*> with the capacity of the standard-binary item (about 1.19E+4932) refuses.
*> The limit: 9.9E+6144 is a value of the item and 1E+6145 is not. 10E+6144
*> has an exponent within the limit and a magnitude beyond it.
IDENTIFICATION DIVISION.
PROGRAM-ID. TNVFEXP.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P PIC 99.
01 X REDEFINES P PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION TEST-NUMVAL-F("1E+99") TO P DISPLAY X
    MOVE FUNCTION TEST-NUMVAL-F("1E+6000") TO P DISPLAY X
    MOVE FUNCTION TEST-NUMVAL-F("1E+12345") TO P DISPLAY X
    MOVE FUNCTION TEST-NUMVAL-F("1E+9999") TO P DISPLAY X
    MOVE FUNCTION TEST-NUMVAL-F("1.5E+9999") TO P DISPLAY X
    MOVE FUNCTION TEST-NUMVAL-F("9.9E+6144") TO P DISPLAY X
    MOVE FUNCTION TEST-NUMVAL-F("1E+6145") TO P DISPLAY X
    MOVE FUNCTION TEST-NUMVAL-F("10E+6144") TO P DISPLAY X
    STOP RUN.
