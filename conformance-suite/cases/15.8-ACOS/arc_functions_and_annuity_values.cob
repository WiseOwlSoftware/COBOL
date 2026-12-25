*>--- conformance-case
*> id: arc_functions_and_annuity_values
*> rules: [RV-15.7.4-1, RV-15.8.4-1, RV-15.10.4-1, RV-15.11.4-1,
*>    RV-15.9.4-1, 2002-RV-15.8.3-1, 2014-RV-15.7.3-1,
*>    2002-RV-15.6.3-1, 2002-RV-15.7.3-1, 2014-RV-15.8.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:15.8.4 RV1, §2023:15.10.4 RV1, §2023:15.11.4 RV1: "The returned
*> value is the approximation of the arccosine of argument-1 and is greater
*> than or equal to zero and less than or equal to π", the arcsine from
*> -π/2 to +π/2, and the arctangent between -π/2 and +π/2.
*> ACOS(-1) = π = 3.14159..., ACOS(0) = π/2 = 1.57079..., ACOS(0.5) = π/3 = 1.04719...
*> ASIN(-1) = -π/2, ASIN(0.5) = π/6 = 0.52359...
*> ATAN(-1) = -π/4 = -0.78539...; ATAN(99999999) is below π/2 = 1.5707963267...
*>   by 0.00000001, and the 99999999 of the negative above -π/2.
*> To 4 decimal places. A compiler that takes another branch of the
*> arccosine or gives degrees prints other values.
*> §2023:15.7.4 RV1: ABS is (argument-1) for a positive argument-1 or zero,
*> (- (argument-1)) for a negative one. §2023:15.9.4 RV1 (§2002:15.8.3
*> RV1): ANNUITY is (1 / (argument-2)) for the rate zero, 1 / 4 = 0.25, and
*> otherwise (argument-1 / (1 - (1 + argument-1) ** (- (argument-2)))): of
*> 1 and 1, 1 / (1 - 1/2) = 2; of 1 and 2, 1 / (1 - 1/4) = 1.3333.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARCVAL02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC -99.9999.
01 M1 PIC S9 VALUE -1.
01 BIG PIC S9(8) VALUE 99999999.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E ROUNDED = FUNCTION ACOS(M1)
    DISPLAY "ACOS(-1)  " E
    COMPUTE E ROUNDED = FUNCTION ACOS(0)
    DISPLAY "ACOS(0)   " E
    COMPUTE E ROUNDED = FUNCTION ACOS(0.5)
    DISPLAY "ACOS(0.5) " E
    COMPUTE E ROUNDED = FUNCTION ASIN(M1)
    DISPLAY "ASIN(-1)  " E
    COMPUTE E ROUNDED = FUNCTION ASIN(0.5)
    DISPLAY "ASIN(0.5) " E
    COMPUTE E ROUNDED = FUNCTION ATAN(M1)
    DISPLAY "ATAN(-1)  " E
    IF FUNCTION ACOS(M1) < 3.1415926536
        DISPLAY "ACOS NOT ABOVE PI"
    END-IF
    IF FUNCTION ASIN(M1) > -1.5707963268
        DISPLAY "ASIN NOT BELOW MINUS HALF PI"
    END-IF
    IF FUNCTION ATAN(BIG) > 1.57 AND FUNCTION ATAN(BIG) < 1.5707963267
        DISPLAY "ATAN BELOW HALF PI"
    END-IF
    COMPUTE BIG = - BIG
    IF FUNCTION ATAN(BIG) < -1.57 AND FUNCTION ATAN(BIG) > -1.5707963267
        DISPLAY "ATAN ABOVE MINUS HALF PI"
    END-IF
    COMPUTE E = FUNCTION ABS(17.25)
    DISPLAY "ABS(17.25)     " E
    COMPUTE E = FUNCTION ABS(-4.5)
    DISPLAY "ABS(-4.5)      " E
    COMPUTE E = FUNCTION ABS(0)
    DISPLAY "ABS(0)         " E
    COMPUTE E ROUNDED = FUNCTION ANNUITY(0 4)
    DISPLAY "ANNUITY(0 4)   " E
    COMPUTE E ROUNDED = FUNCTION ANNUITY(1 1)
    DISPLAY "ANNUITY(1 1)   " E
    COMPUTE E ROUNDED = FUNCTION ANNUITY(1 2)
    DISPLAY "ANNUITY(1 2)   " E
    STOP RUN.
