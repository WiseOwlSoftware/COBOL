*>--- conformance-case
*> id: locale_function_arguments_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.52.3-1, 2014-AR-15.48.2-1, 2002-AR-15.41.2-1, AR-15.53.3-1,
*>    2014-AR-15.49.2-1, 2002-AR-15.42.2-1, AR-15.51.3-4,
*>    2014-AR-15.47.2-4, 2002-AR-15.40.2-4, AR-15.52.3-3,
*>    2014-AR-15.48.2-3, 2002-AR-15.41.2-3, AR-15.53.3-4,
*>    2014-AR-15.49.2-4, 2002-AR-15.42.2-4]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2002:8.4.2.2.2 SR6, §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8, a syntax
*> rule: "Specific rules governing the number, class, category, and type of
*> argument-1 are given for intrinsic functions in the definition of that
*> intrinsic function".
*> The control of tests that put a numeric item in the place of the date or
*> the time, or a name that no LOCALE clause has in the place of L1.
*> Fails if a legal argument is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCARG02.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC X(8) VALUE "20021231".
01 T PIC X(6) VALUE "134507".
01 ND PIC 9(8) VALUE 20021231.
01 NT PIC 9(6) VALUE 134507.
01 R PIC X(80).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LOCALE-COMPARE("A" "A" L1) TO R
    DISPLAY "COMPARE " R (1:1)
    MOVE SPACES TO R
    MOVE FUNCTION LOCALE-DATE(D) TO R
    IF R NOT = SPACES DISPLAY "DATE" ELSE DISPLAY "NO DATE" END-IF
    MOVE SPACES TO R
    MOVE FUNCTION LOCALE-DATE(D L1) TO R
    IF R NOT = SPACES DISPLAY "DATE OF L1" ELSE DISPLAY "NO DATE" END-IF
    MOVE SPACES TO R
    MOVE FUNCTION LOCALE-TIME(T) TO R
    IF R NOT = SPACES DISPLAY "TIME" ELSE DISPLAY "NO TIME" END-IF
    MOVE SPACES TO R
    MOVE FUNCTION LOCALE-TIME(T L1) TO R
    IF R NOT = SPACES DISPLAY "TIME OF L1" ELSE DISPLAY "NO TIME" END-IF
    STOP RUN.
