*>--- conformance-case
*> id: numeric_type_functions_return_fractions
*> rules: [GR-15.2-4, RV-15.27.1-p2, RV-15.34.1-p2, RV-15.35.1-p2,
*>    RV-15.42.1-p2, RV-15.43.1-T1.1, RV-15.43.1-T1.3,
*>    RV-15.43.1-T1.4, RV-15.55.1-p2, RV-15.56.1-p2, RV-15.58.1-T1.1,
*>    RV-15.58.1-T1.3, RV-15.58.1-T1.4, RV-15.59.1-T1.6,
*>    RV-15.60.1-p2, RV-15.61.1-p2, RV-15.62.1-p2, RV-15.63.1-T1.6,
*>    RV-15.88.1-T1.2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:15.2 GR5 gives an integer function no digits to the right of
*> the decimal point. These functions are of type numeric, so each
*> returns the fraction its value has. HIGHEST-ALGEBRAIC and LOWEST-
*> ALGEBRAIC take a numeric-edited item of usage display (class
*> alphanumeric), one of usage national (class national) and a numeric
*> item. MAX, MIN and SUM take integer arguments beside one that is
*> not.
*> E 2.718.., EXP(1) the same, EXP10(0.5) 3.162.., LOG(10) 2.302..,
*> LOG10(2) 0.301.., each rounded to two places; the extremes are those
*> of the pictures.
*> Fails if a function is of type integer: its line has no fraction.
IDENTIFICATION DIVISION.
PROGRAM-ID. NUMFRAC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC -(6)9.99.
01 ED PIC -99.99.
01 NED PIC -9.99 USAGE NATIONAL.
01 NUM PIC S9V99.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R ROUNDED = FUNCTION E
    DISPLAY "E             " R
    COMPUTE R ROUNDED = FUNCTION EXP(1)
    DISPLAY "EXP           " R
    COMPUTE R ROUNDED = FUNCTION EXP10(0.5)
    DISPLAY "EXP10         " R
    COMPUTE R ROUNDED = FUNCTION FRACTION-PART(1.25)
    DISPLAY "FRACTION-PART " R
    COMPUTE R ROUNDED = FUNCTION LOG(10)
    DISPLAY "LOG           " R
    COMPUTE R ROUNDED = FUNCTION LOG10(2)
    DISPLAY "LOG10         " R
    COMPUTE R ROUNDED = FUNCTION HIGHEST-ALGEBRAIC(ED)
    DISPLAY "HIGHEST ALNUM " R
    COMPUTE R ROUNDED = FUNCTION HIGHEST-ALGEBRAIC(NED)
    DISPLAY "HIGHEST NAT   " R
    COMPUTE R ROUNDED = FUNCTION HIGHEST-ALGEBRAIC(NUM)
    DISPLAY "HIGHEST NUM   " R
    COMPUTE R ROUNDED = FUNCTION LOWEST-ALGEBRAIC(ED)
    DISPLAY "LOWEST ALNUM  " R
    COMPUTE R ROUNDED = FUNCTION LOWEST-ALGEBRAIC(NED)
    DISPLAY "LOWEST NAT    " R
    COMPUTE R ROUNDED = FUNCTION LOWEST-ALGEBRAIC(NUM)
    DISPLAY "LOWEST NUM    " R
    COMPUTE R ROUNDED = FUNCTION MAX(1 4.5 3)
    DISPLAY "MAX           " R
    COMPUTE R ROUNDED = FUNCTION MIN(2 1.5 3)
    DISPLAY "MIN           " R
    COMPUTE R ROUNDED = FUNCTION MEAN(1 2)
    DISPLAY "MEAN          " R
    COMPUTE R ROUNDED = FUNCTION MEDIAN(1 2)
    DISPLAY "MEDIAN        " R
    COMPUTE R ROUNDED = FUNCTION MIDRANGE(1 2)
    DISPLAY "MIDRANGE      " R
    COMPUTE R ROUNDED = FUNCTION SUM(1 2.5)
    DISPLAY "SUM           " R
    STOP RUN.
