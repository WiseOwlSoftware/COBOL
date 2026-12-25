*>--- conformance-case
*> id: numeric_functions_return_fractions
*> rules: [RV-15.77.1-p2, RV-15.86.1-p2, RV-15.98.1-p2, 2014-RV-15.71-T1.2,
*>    2002-RV-15.63-T1.2, 2002-RV-15.48-p2, 2002-RV-15.49-p2,
*>    2002-RV-15.6-T1.2, 2002-RV-15.46-T1.4, 2014-RV-15.64-p2,
*>    2002-RV-15.56-p2, 2002-RV-15.79.3-1, RV-15.75.1-p2, 2014-RV-15.70-p2,
*>    2002-RV-15.62-p2, 2002-RV-15.5-T22.51, 2014-RV-15.6-T22.58,
*>    RV-15.6-T21.63]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The type of these functions is numeric, or numeric with a numeric
*> argument that is not an integer: the value has a fraction, which an
*> integer function cannot return (§2023:15.2). REM(7.5 2) is 7.5 - 2 *
*> 3. The variance of 1 and 2 is 0.25, its square root 0.50; of one value
*> it is 0.
*> RANDOM returns a value from 0 to below 1, so an integer function would
*> return 0 each time; ten numbers of a sequence are not all 0.
IDENTIFICATION DIVISION.
PROGRAM-ID. NUMFRAC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC -(3)9.99.
01 N-ABS PIC S9(3)V9 VALUE -3.5.
01 N-LOW PIC S99V99.
01 N-FOUND PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E ROUNDED = FUNCTION REM(7.5 2)
    DISPLAY "REM      " E
    COMPUTE E ROUNDED = FUNCTION STANDARD-DEVIATION(1 2)
    DISPLAY "STD-DEV  " E
    COMPUTE E ROUNDED = FUNCTION VARIANCE(1 2)
    DISPLAY "VARIANCE " E
    COMPUTE E ROUNDED = FUNCTION VARIANCE(7)
    DISPLAY "VARIANCE " E
    COMPUTE E ROUNDED = FUNCTION RANGE(1.5 4 2)
    DISPLAY "RANGE    " E
    COMPUTE E ROUNDED = FUNCTION MEAN(1 2)
    DISPLAY "MEAN     " E
    COMPUTE E ROUNDED = FUNCTION MEDIAN(4 1 3 9)
    DISPLAY "MEDIAN   " E
    COMPUTE E ROUNDED = FUNCTION ABS(N-ABS)
    DISPLAY "ABS      " E
    COMPUTE E ROUNDED = FUNCTION LOWEST-ALGEBRAIC(N-LOW)
    DISPLAY "LOWEST   " E
    COMPUTE E ROUNDED = FUNCTION NUMVAL-F("-2.5E-1")
    DISPLAY "NUMVAL-F " E
    IF FUNCTION RANDOM(5) > 0 MOVE 1 TO N-FOUND END-IF
    PERFORM 9 TIMES
       IF FUNCTION RANDOM > 0 MOVE 1 TO N-FOUND END-IF
    END-PERFORM
    IF N-FOUND = 1 DISPLAY "RANDOM   A FRACTION"
    ELSE DISPLAY "RANDOM   ALWAYS 0" END-IF
    STOP RUN.
