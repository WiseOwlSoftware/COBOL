*>--- conformance-case
*> id: locale-date-of-a-numeric-item
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.52.3-1, 2014-AR-15.48.2-1, 2002-AR-15.41.2-1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: locale_function_arguments_control
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2002:8.4.2.2.2 SR6, §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8, a syntax
*> rule: "Specific rules governing the number, class, category, and type of
*> argument-1 are given for intrinsic functions in the definition of that
*> intrinsic function".
*> §2002:15.41.2 AR1 is such a rule: "Argument-1 shall be of class
*> alphanumeric or national". ND is numeric.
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
    MOVE FUNCTION LOCALE-DATE(ND) TO R *> <<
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
