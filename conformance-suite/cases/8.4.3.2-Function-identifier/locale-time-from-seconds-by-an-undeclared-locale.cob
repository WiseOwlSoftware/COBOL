*>--- conformance-case
*> id: locale-time-from-seconds-by-an-undeclared-locale
*> rules: [2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8, AR-15.54.3-2,
*>    2014-AR-15.50.2-2]
*> flag: {kind: syntax, at: {from: 2014},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: locale_time_from_seconds_control
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8, a syntax rule: "Specific
*> rules governing the number, class, category, and type of argument-1 are
*> given for intrinsic functions in the definition of that intrinsic
*> function".
*> §2014:15.50.2 AR2 is such a rule, for the type of an argument:
*> "Locale-name-1 shall be associated with a locale in the SPECIAL-NAMES
*> paragraph." No LOCALE clause names NOPE.
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCARG14.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC X(80) VALUE SPACES.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(45296 NOPE) TO R *> <<
    IF R NOT = SPACES DISPLAY "TIME OF L1" ELSE DISPLAY "NO TIME" END-IF
    STOP RUN.
