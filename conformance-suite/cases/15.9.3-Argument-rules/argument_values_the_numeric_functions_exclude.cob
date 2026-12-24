*>--- conformance-case
*> id: argument_values_the_numeric_functions_exclude
*> rules: [AR-15.9.3-2, AR-15.9.3-3, AR-15.36.3-1, AR-15.56.3-2,
*>    AR-15.74.3-2, AR-15.75.3-2, AR-15.23.3-1, AR-15.23.3-2,
*>    AR-15.24.3-1]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> Each function first takes the last value its rule allows, then a
*> value the rule excludes. §2023:15.3: "If the evaluation of an
*> argument results in an incorrect value for that argument" ... "the
*> EC-ARGUMENT-FUNCTION exception condition is set to exist"; the
*> declarative runs and RESUME goes on with the next statement.
*> ANNUITY (§2023:15.9.4): a rate of 0 gives 1 / 4 = 0.25; a rate below
*> zero and a count of periods of 0 or below are excluded.
*> FACTORIAL(0) is 1; -1 is excluded.
*> LOG10(1) is 0; 0 and -1 are excluded.
*> PRESENT-VALUE (§2023:15.74.4): with the rate -0.5 the amounts 1 and
*> 1 give 1 / 0.5 + 1 / 0.25 = 6; the rate -1 and one below it are
*> excluded.
*> RANDOM: the seed 0 is allowed, -1 is excluded.
*> DATE-TO-YYYYMMDD: 999999 is allowed and 1000000, 0 and -1 are not.
*> Argument-2 is an integer of either sign: with 10 in 2002 the last
*> year is 2012, so 85 is 1985; with -10 in 1994 it is 1984, so 98 is
*> 1898; 991231 with 0 in 2002 is of 1999.
*> DAY-OF-INTEGER: 1 is January 1, 1601, and 3067671 is December 31,
*> 9999, the last value of the integer date form (§2023:15.5.2); 0 and
*> 3067672 are excluded.
*> Fails if an excluded value is taken: its EXCLUDED line is missing.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGVALUE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ZR PIC S9(4) VALUE 0.
01 M1 PIC S9(4) VALUE -1.
01 LOW-RATE PIC S9V99 VALUE -0.01.
01 HALF-RATE PIC S9V99 VALUE -0.50.
01 LOWER-RATE PIC S9V99 VALUE -1.50.
01 D6 PIC S9(7) VALUE 999999.
01 D7 PIC S9(7) VALUE 1000000.
01 LAST-DAY PIC S9(7) VALUE 3067671.
01 R PIC S9(8)V99.
01 E PIC -(8)9.99.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "         EXCLUDED".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    DISPLAY "ANNUITY"
    COMPUTE R ROUNDED = FUNCTION ANNUITY(ZR 4)
    PERFORM SHOW-R
    COMPUTE R = FUNCTION ANNUITY(LOW-RATE 4)
    COMPUTE R = FUNCTION ANNUITY(0.1 ZR)
    COMPUTE R = FUNCTION ANNUITY(0.1 M1)
    DISPLAY "FACTORIAL"
    COMPUTE R = FUNCTION FACTORIAL(ZR)
    PERFORM SHOW-R
    COMPUTE R = FUNCTION FACTORIAL(M1)
    DISPLAY "LOG10"
    COMPUTE R ROUNDED = FUNCTION LOG10(ZR + 1)
    PERFORM SHOW-R
    COMPUTE R = FUNCTION LOG10(ZR)
    COMPUTE R = FUNCTION LOG10(M1)
    DISPLAY "PRESENT-VALUE"
    COMPUTE R ROUNDED = FUNCTION PRESENT-VALUE(HALF-RATE 1 1)
    PERFORM SHOW-R
    COMPUTE R = FUNCTION PRESENT-VALUE(M1 1 1)
    COMPUTE R = FUNCTION PRESENT-VALUE(LOWER-RATE 1 1)
    DISPLAY "RANDOM"
    IF FUNCTION RANDOM(ZR) < 1 DISPLAY "         TAKEN" END-IF
    COMPUTE R = FUNCTION RANDOM(M1)
    DISPLAY "DATE-TO-YYYYMMDD"
    COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(851003 10 2002)
    PERFORM SHOW-R
    COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(981002 (-10) 1994)
    PERFORM SHOW-R
    COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(991231 ZR 2002)
    PERFORM SHOW-R
    IF FUNCTION DATE-TO-YYYYMMDD(D6 10 2002) > 0
        DISPLAY "         TAKEN" END-IF
    COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(D7 10 2002)
    COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(ZR 10 2002)
    COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(M1 10 2002)
    DISPLAY "DAY-OF-INTEGER"
    COMPUTE R = FUNCTION DAY-OF-INTEGER(ZR + 1)
    PERFORM SHOW-R
    COMPUTE R = FUNCTION DAY-OF-INTEGER(ZR)
    COMPUTE R = FUNCTION DAY-OF-INTEGER(LAST-DAY)
    PERFORM SHOW-R
    ADD 1 TO LAST-DAY
    COMPUTE R = FUNCTION DAY-OF-INTEGER(LAST-DAY)
    DISPLAY "END"
    STOP RUN.
SHOW-R.
    MOVE R TO E
    DISPLAY E.
