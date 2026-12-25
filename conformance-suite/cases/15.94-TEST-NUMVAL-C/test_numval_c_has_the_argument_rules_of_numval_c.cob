*>--- conformance-case
*> id: test_numval_c_has_the_argument_rules_of_numval_c
*> rules: [RV-15.94.4-1, 2014-RV-15.87.3-1, AR-15.68.3-2, 2014-AR-15.63.2-2]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:15.94.3 AR1 and §2014:15.87.2 AR1 give TEST-NUMVAL-C the argument
*> rules of NUMVAL-C, §2023:15.68.3 and §2014:15.63.2. Of argument-2, in the
*> item CS, AR2 says that leading and trailing spaces are ignored, that it
*> "shall contain at least one non-space character" and shall not contain a
*> digit, one of * + - , . or the letters CR or DB in capitals or small
*> letters. A value that breaks a rule raises EC-ARGUMENT-FUNCTION.
*> With ANYCASE the currency string is found in any mixture of capitals and
*> small letters, without it the first letter of usd is the character in error.
*> Fails if the spaces belong to the string, if ANYCASE changes nothing, or if
*> an argument-2 that is no currency string is taken as one.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. TNVCARG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CS PIC X(5).
01 E PIC Z9.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "  " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE " USD " TO CS
    MOVE FUNCTION TEST-NUMVAL-C("USD5" CS) TO E
    DISPLAY "SPACES IGNORED " E
    MOVE FUNCTION TEST-NUMVAL-C("usd5" CS) TO E
    DISPLAY "CASE           " E
    MOVE FUNCTION TEST-NUMVAL-C("uSd5" CS ANYCASE) TO E
    DISPLAY "ANYCASE        " E
    DISPLAY "SPACES"
    MOVE SPACES TO CS
    MOVE FUNCTION TEST-NUMVAL-C("5" CS) TO E
    DISPLAY "DIGIT"
    MOVE "U1" TO CS
    MOVE FUNCTION TEST-NUMVAL-C("5" CS) TO E
    DISPLAY "PLUS SIGN"
    MOVE "U+" TO CS
    MOVE FUNCTION TEST-NUMVAL-C("5" CS) TO E
    DISPLAY "CR"
    MOVE "XcRX" TO CS
    MOVE FUNCTION TEST-NUMVAL-C("5" CS) TO E
    DISPLAY "END"
    STOP RUN.
