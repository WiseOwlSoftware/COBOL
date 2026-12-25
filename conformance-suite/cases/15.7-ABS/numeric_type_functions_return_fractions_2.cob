*>--- conformance-case
*> id: numeric_type_functions_return_fractions_2
*> rules: [2002-RV-15.6-T1.2, 2002-RV-15.7-p2, 2002-RV-15.8-p2,
*>    2002-RV-15.9-p2, 2002-RV-15.10-p2, 2002-RV-15.15-p2,
*>    2002-RV-15.60-p2, 2002-RV-15.61-p2, 2002-RV-15.63-T1.2,
*>    2002-RV-15.64-p2, 2002-RV-15.67-p2, 2002-RV-15.68-p2,
*>    2002-RV-15.70-p2, 2002-RV-15.72-p2, 2002-RV-15.79-p2,
*>    2014-RV-15.7-T1.2, 2014-RV-15.8-p2, 2014-RV-15.9-p2,
*>    2014-RV-15.10-p2, 2014-RV-15.11-p2, 2014-RV-15.17-p2,
*>    2014-RV-15.68-p2, 2014-RV-15.69-p2, 2014-RV-15.71-T1.2,
*>    2014-RV-15.72-p2, 2014-RV-15.77-p2, 2014-RV-15.78-p2,
*>    2014-RV-15.80-p2, 2014-RV-15.82-p2, 2014-RV-15.91-p2,
*>    RV-15.7.1-T1.2, RV-15.8.1-p2, RV-15.20.1-p2, RV-15.73.1-p2,
*>    RV-15.74.1-p2, RV-15.76.1-T1.2, RV-15.89.1-p2, RV-15.98.1-p2,
*>    2002-RV-15.5-T22.56, RV-15.6-T21.68, 2014-RV-15.6-T22.63,
*>    2002-GR-15.5-p4, 2014-GR-15.6-p4, GR-15.6-p4, RV-15.6-T21.80, 2014-RV-15.6-T22.76, RV-15.6-T21.83, RV-15.6-T21.92,
*>    2014-RV-15.6-T22.2, RV-15.6-T21.2, 2014-RV-15.6-T22.4,
*>    RV-15.6-T21.4, 2002-RV-15.5-T22.65, 2014-RV-15.6-T22.74,
*>    2014-RV-15.6-T22.85]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:15.1 GR5 gives an integer function no digits to the right of
*> the decimal point. These functions are of type numeric, so each
*> returns the fraction its value has; RANGE takes an integer argument
*> beside one that is not.
*> ABS(-2.5) 2.5; ACOS(0.5) and ASIN(0.5), a third and a sixth of pi,
*> 1.047.. and 0.523..; ATAN(1) 0.785..; COS(1) 0.540..; SIN(1)
*> 0.841..; TAN(1) 1.557..; PI 3.141..; ANNUITY(0 4) 1 / 4;
*> PRESENT-VALUE(1 1) 1 / 2; RANGE(1 2.5) 1.5; REM(2.5 1) 0.5; SQRT(2)
*> 1.414..; the variance of 1 and 2 is 0.25 and its root 0.5: each
*> rounded to two places.
*> Fails if a function is of type integer: its line has no fraction.
IDENTIFICATION DIVISION.
PROGRAM-ID. NUMFRAC2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC -(6)9.99.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R ROUNDED = FUNCTION ABS(-2.5)
    DISPLAY "ABS                " R
    COMPUTE R ROUNDED = FUNCTION ACOS(0.5)
    DISPLAY "ACOS               " R
    COMPUTE R ROUNDED = FUNCTION ANNUITY(0 4)
    DISPLAY "ANNUITY            " R
    COMPUTE R ROUNDED = FUNCTION ASIN(0.5)
    DISPLAY "ASIN               " R
    COMPUTE R ROUNDED = FUNCTION ATAN(1)
    DISPLAY "ATAN               " R
    COMPUTE R ROUNDED = FUNCTION COS(1)
    DISPLAY "COS                " R
    COMPUTE R ROUNDED = FUNCTION PI
    DISPLAY "PI                 " R
    COMPUTE R ROUNDED = FUNCTION PRESENT-VALUE(1 1)
    DISPLAY "PRESENT-VALUE      " R
    COMPUTE R ROUNDED = FUNCTION RANGE(1 2.5)
    DISPLAY "RANGE              " R
    COMPUTE R ROUNDED = FUNCTION REM(2.5 1)
    DISPLAY "REM                " R
    COMPUTE R ROUNDED = FUNCTION SIN(1)
    DISPLAY "SIN                " R
    COMPUTE R ROUNDED = FUNCTION SQRT(2)
    DISPLAY "SQRT               " R
    COMPUTE R ROUNDED = FUNCTION STANDARD-DEVIATION(1 2)
    DISPLAY "STANDARD-DEVIATION " R
    COMPUTE R ROUNDED = FUNCTION TAN(1)
    DISPLAY "TAN                " R
    COMPUTE R ROUNDED = FUNCTION VARIANCE(1 2)
    DISPLAY "VARIANCE           " R
    STOP RUN.
