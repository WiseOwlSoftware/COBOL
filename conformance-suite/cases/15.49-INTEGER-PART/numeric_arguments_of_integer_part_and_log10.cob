*>--- conformance-case
*> id: numeric_arguments_of_integer_part_and_log10
*> rules: [AR-15.49.3-1, AR-15.56.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:15.49.3 AR1 and §2023:15.56.3 AR1: argument-1 "shall be of
*> class numeric": a numeric item with a fraction, a literal, an
*> arithmetic expression, and a numeric function. INTEGER-PART
*> (§2023:15.49.4) drops the fraction towards zero: 3 of 3.7, -3 of
*> -3.7, 3 of 7 / 2, 5 of 5.5. LOG10 of 100 is 2, of 0.01 is -2, of 10
*> * 100 is 3, and of the absolute value of -10 is 1, each rounded to
*> two places.
*> Fails if one of them is refused or taken as an integer (LOG10 of
*> 0.01).
IDENTIFICATION DIVISION.
PROGRAM-ID. NUMARGS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P PIC S9V9 VALUE 3.7.
01 H PIC 9V99 VALUE 0.01.
01 I PIC S99 VALUE -10.
01 E PIC -(4)9.99.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION INTEGER-PART(P) DISPLAY E
    COMPUTE E = FUNCTION INTEGER-PART(-3.7) DISPLAY E
    COMPUTE E = FUNCTION INTEGER-PART(7 / 2) DISPLAY E
    COMPUTE E = FUNCTION INTEGER-PART(FUNCTION ABS(-5.5)) DISPLAY E
    COMPUTE E ROUNDED = FUNCTION LOG10(100) DISPLAY E
    COMPUTE E ROUNDED = FUNCTION LOG10(H) DISPLAY E
    COMPUTE E ROUNDED = FUNCTION LOG10(I * -10 * 10) DISPLAY E
    COMPUTE E ROUNDED = FUNCTION LOG10(FUNCTION ABS(I)) DISPLAY E
    STOP RUN.
