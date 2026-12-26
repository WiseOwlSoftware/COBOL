*>--- conformance-case
*> id: test_numval_c_of_a_missing_locale
*> rules: [2002-AR-15.76.2-3, 2014-AR-15.63.2-6, AR-15.68.3-5,
*>    GR-14.6.13.1.6-T13.68, 2014-GR-14.6.12.1.5-T14.52,
*>    2002-GR-14.5.12.1.5-T14.42]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.9, A.4.12]
*> source-format: free
*>---
*> §2002:15.76.2 AR3: "locale-name-1 shall be associated with a locale in the
*> SPECIAL-NAMES paragraph. If the required locale is not available, the
*> EC-LOCALE-MISSING exception condition is set to exist." §2014:15.87.2 AR1 and
*> §2023:15.94.3 AR1 give TEST-NUMVAL-C the argument rules of NUMVAL-C, which say
*> the same (§2014:15.63.2 AR6, §2023:15.68.3 AR5).
*> A digit is a number in the locale L1, and no locale of LX is available.
*> An amount in a locale has at least one digit (§2023:15.68.3 AR5 b) 7): three
*> spaces have none, and no character of them is in error, so the value is the
*> length and one (§2023:15.94.4 RV1 c), the same in 2002 and 2014).
*> Fails if a declared locale-name is refused, a missing locale goes unnoticed or
*> spaces alone are taken for an amount.
>>TURN EC-LOCALE-MISSING CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. TNLOCALE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE
    LOCALE LX IS SUITE-LOCALE-MISSING.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC 9(2).
01 E PIC Z9.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
H-P.
    DISPLAY "  " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE FUNCTION TEST-NUMVAL-C("1" LOCALE L1) TO R
    MOVE R TO E
    DISPLAY "AVAILABLE " E
    MOVE FUNCTION TEST-NUMVAL-C("   " LOCALE L1) TO R
    MOVE R TO E
    DISPLAY "NO DIGIT  " E
    DISPLAY "MISSING"
    MOVE FUNCTION TEST-NUMVAL-C("1" LOCALE LX) TO R
    DISPLAY "END"
    STOP RUN.
