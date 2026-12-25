*>--- conformance-case
*> id: argument_values_excluded_from_2002
*> rules: [AR-15.10.3-2, 2014-AR-15.10.2-2, 2002-AR-15.9.2-2,
*>    2014-AR-15.9.2-2, 2002-AR-15.8.2-2, 2014-AR-15.9.2-3, 2002-AR-15.8.2-3,
*>    AR-15.13.3-1, 2014-AR-15.12.2-1, 2002-AR-15.11.2-1, AR-15.13.3-2,
*>    2014-AR-15.12.2-2, 2002-AR-15.11.2-2, AR-15.15.3-2, 2014-AR-15.14.2-2,
*>    2002-AR-15.13.2-2, AR-15.9.3-2, AR-15.9.3-3]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> Each function first takes a value at the limit its rule sets, then
*> values the rule excludes, held in data items. "If the evaluation of an
*> argument results in an incorrect value for that argument" and nothing
*> else was raised, "the EC-ARGUMENT-FUNCTION exception condition is set to
*> exist" (§2023:15.3, §2014:15.3, §2002:15.2); the declarative runs and
*> RESUME goes on with the next statement. What the reference returns then
*> is not shown.
*> ANNUITY (§2023:15.9.3 AR2, AR3): the rate 0 is allowed, a rate below it
*>   is not; one period is allowed, 0 and -1 are not. ANNUITY(0 1) = 1.
*> ASIN (§2023:15.10.3 AR2): 1 is allowed (1.5708), 1.01 and -1.01 are not.
*> BOOLEAN-OF-INTEGER (§2023:15.13.3 AR1, AR2): 1 in 1 position is B"1";
*>   -1, and a length of 0 or -1, are excluded.
*> CHAR (§2023:15.15.3 AR2): position 66 of STANDARD-1 is A (code 65); 0 and
*>   -1 are excluded.
*> Fails if an excluded value is taken: its EXCLUDED line is missing. A
*> condition of an allowed value adds a line.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGEXC02.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS ALPH-SEQ.
SPECIAL-NAMES.
    ALPHABET ALPH-SEQ IS STANDARD-1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ZR PIC S9(4) VALUE 0.
01 P1 PIC S9(4) VALUE 1.
01 M1 PIC S9(4) VALUE -1.
01 P66 PIC S9(4) VALUE 66.
01 RATE PIC S9V99 VALUE -0.01.
01 OVER PIC S9V99 VALUE 1.01.
01 UNDER PIC S9V99 VALUE -1.01.
01 R PIC S9(4)V9(4).
01 E PIC -9.9999.
01 B PIC 1(4) USAGE DISPLAY.
01 B1 PIC 1 USAGE DISPLAY.
01 C PIC X.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "  EXCLUDED".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    DISPLAY "ANNUITY"
    COMPUTE E ROUNDED = FUNCTION ANNUITY(ZR P1)
    DISPLAY "  " E
    COMPUTE R = FUNCTION ANNUITY(RATE 4)
    COMPUTE R = FUNCTION ANNUITY(0.1 ZR)
    COMPUTE R = FUNCTION ANNUITY(0.1 M1)
    DISPLAY "ASIN"
    COMPUTE E ROUNDED = FUNCTION ASIN(P1)
    DISPLAY "  " E
    COMPUTE R = FUNCTION ASIN(OVER)
    COMPUTE R = FUNCTION ASIN(UNDER)
    DISPLAY "BOOLEAN-OF-INTEGER"
    MOVE FUNCTION BOOLEAN-OF-INTEGER(P1 P1) TO B1
    IF B1 = B"1" DISPLAY "  TAKEN" END-IF
    MOVE FUNCTION BOOLEAN-OF-INTEGER(M1 4) TO B
    MOVE FUNCTION BOOLEAN-OF-INTEGER(P1 ZR) TO B
    MOVE FUNCTION BOOLEAN-OF-INTEGER(P1 M1) TO B
    DISPLAY "CHAR"
    MOVE FUNCTION CHAR(P66) TO C
    DISPLAY "  " C
    MOVE FUNCTION CHAR(ZR) TO C
    MOVE FUNCTION CHAR(M1) TO C
    DISPLAY "END"
    STOP RUN.
