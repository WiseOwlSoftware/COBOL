*>--- conformance-case
*> id: numval_f_is_exact_in_standard_decimal
*> rules: [2014-RV-15.64.3-3, RV-15.69.4-3]
*> accept: {from: 2014}
*> requires: [A.3-3]
*> source-format: free
*>---
*> §2014:15.64.3 RV3: "If standard or standard-decimal arithmetic is in
*> effect, the returned value is the numeric value represented by
*> argument-1." One tenth and a number of 25 digits have no exact binary
*> floating-point value of usual size; every digit is shown.
*> Fails if the text goes through a binary floating-point number.
IDENTIFICATION DIVISION.
PROGRAM-ID. NVFEXACT.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 9.9(28).
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION NUMVAL-F("1E-1")
    DISPLAY E
    COMPUTE E = FUNCTION NUMVAL-F("123456789012345678901234.5E-24")
    DISPLAY E
    STOP RUN.
