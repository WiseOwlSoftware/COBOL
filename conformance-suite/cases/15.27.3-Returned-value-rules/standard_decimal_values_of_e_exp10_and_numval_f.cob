*>--- conformance-case
*> id: standard_decimal_values_of_e_exp10_and_numval_f
*> rules: [RV-15.27.3-3, RV-15.35.4-1, RV-15.69.4-3]
*> accept: {from: 2023}
*> requires: [A.3-3]
*> source-format: free
*>---
*> Under ARITHMETIC IS STANDARD-DECIMAL the value is that of the text,
*> exact.
*> §2023:15.27.3 RV3: E is 2.718281828459045235360287471352662. Less
*> its first 28 decimals, 2.7182818284590452353602874713, it is 52662
*> at the 33rd decimal, so 10 ** 33 times the difference is 52662.
*> §2023:15.35.4 RV1: EXP10 is (10 ** (argument-1)): 10 ** 23 is one
*> and 23 zeros, 10 ** 0 is 1, 10 ** -3 is 0.001, and EXP10(0.5) equals
*> 10 ** 0.5.
*> §2023:15.69.4 RV3: "the returned value is the numeric value
*> represented by argument-1". 1.23456789012345678901E+5 is
*> 123456.789012345678901, and ten values of 0.1E+0 add up to 1.
*> Fails if a value is rounded to fewer digits: a binary value of 53
*> bits has 16 or 17 of them.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDVALUES.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E5 PIC Z(8)9.99.
01 E24 PIC Z(23)9.
01 E3 PIC 9.9(4).
01 E15 PIC Z(5)9.9(15).
01 TOTAL PIC 9V9(20) VALUE 0.
01 E20 PIC 9.9(20).
01 F2 PIC X(30) VALUE "1.23456789012345678901E+5".
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E5 = (FUNCTION E - 2.7182818284590452353602874713)
        * 10 ** 33
    DISPLAY "E       " E5
    COMPUTE E24 = FUNCTION EXP10(23)
    DISPLAY "EXP10   " E24
    COMPUTE E3 = FUNCTION EXP10(0)
    DISPLAY "EXP10   " E3
    COMPUTE E3 = FUNCTION EXP10(-3)
    DISPLAY "EXP10   " E3
    IF FUNCTION EXP10(0.5) = 10 ** 0.5 DISPLAY "EXP10   EQUAL"
    ELSE DISPLAY "EXP10   NOT EQUAL" END-IF
    COMPUTE E15 = FUNCTION NUMVAL-F(F2)
    DISPLAY "NUMVAL-F " E15
    PERFORM 10 TIMES
        COMPUTE TOTAL = TOTAL + FUNCTION NUMVAL-F("0.1E+0")
    END-PERFORM
    MOVE TOTAL TO E20
    DISPLAY "NUMVAL-F " E20
    STOP RUN.
