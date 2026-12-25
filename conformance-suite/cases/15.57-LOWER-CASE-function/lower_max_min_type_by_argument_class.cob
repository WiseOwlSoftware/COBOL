*>--- conformance-case
*> id: lower_max_min_type_by_argument_class
*> rules: [RV-15.57.1-T1.1, RV-15.57.1-T1.2, RV-15.57.1-T1.3,
*>    RV-15.59.1-T1.1, RV-15.63.1-T1.1, RV-15.6-T21.91,
*>    2002-RV-15.45-T1.1, 2002-RV-15.45-T1.2, 2002-RV-15.45-T1.3,
*>    2002-RV-15.47-T1.1, 2002-RV-15.51-T1.1, 2002-RV-15.78-T1.1,
*>    2002-RV-15.78-T1.2, 2002-RV-15.78-T1.3, 2002-RV-15.78.3-1,
*>    2014-RV-15.53-T1.1, 2014-RV-15.53-T1.2, 2014-RV-15.53-T1.3,
*>    2014-RV-15.55-T1.1, 2014-RV-15.59-T1.1, 2014-RV-15.90-T1.1,
*>    2014-RV-15.90-T1.2, 2014-RV-15.90-T1.3, RV-15.97.1-T1.1,
*>    RV-15.97.1-T1.2, RV-15.97.1-T1.3, 2002-RV-15.5-T22.73, 2002-RV-15.5-T22.77,
*>    RV-15.97.4-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> LOWER-CASE, MAX and MIN of alphabetic arguments are alphanumeric,
*> not alphabetic: TEST-NUMVAL takes no alphabetic argument
*> (§2023:15.93.3 AR1), and it takes them. The first character of AB is
*> no digit, so it returns 1. LOWER-CASE of an alphanumeric argument is
*> alphanumeric, a sending operand of STRING into an alphanumeric item;
*> of a national argument it is national, which is the class DISPLAY-OF
*> demands (§2023:15.26.3 AR1). UPPER-CASE the same for its three
*> classes.
*> Fails if a result has the class of the alphabetic argument, or if a
*> national one becomes alphanumeric: the program is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. CASETYPE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AL PIC A(2) VALUE "AB".
01 AN PIC X(4) VALUE "Ab1C".
01 NA PIC N(4) VALUE N"Ab1C".
01 X PIC X(4).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION TEST-NUMVAL(FUNCTION LOWER-CASE(AL)) TO E
    DISPLAY "LOWER-CASE ALPHABETIC " E
    MOVE FUNCTION TEST-NUMVAL(FUNCTION UPPER-CASE(AL)) TO E
    DISPLAY "UPPER-CASE ALPHABETIC " E
    MOVE FUNCTION TEST-NUMVAL(FUNCTION MAX(AL AL)) TO E
    DISPLAY "MAX ALPHABETIC        " E
    MOVE FUNCTION TEST-NUMVAL(FUNCTION MIN(AL AL)) TO E
    DISPLAY "MIN ALPHABETIC        " E
    DISPLAY "LOWER-CASE [" FUNCTION LOWER-CASE(AL) "]"
    DISPLAY "UPPER-CASE [" FUNCTION UPPER-CASE("ab") "]"
    MOVE SPACES TO X
    STRING FUNCTION LOWER-CASE(AN) DELIMITED BY SIZE INTO X
    DISPLAY "LOWER-CASE [" X "]"
    DISPLAY "UPPER-CASE [" FUNCTION UPPER-CASE(AN) "]"
    MOVE FUNCTION DISPLAY-OF(FUNCTION LOWER-CASE(NA)) TO X
    DISPLAY "LOWER-CASE NATIONAL [" X "]"
    MOVE FUNCTION DISPLAY-OF(FUNCTION UPPER-CASE(NA)) TO X
    DISPLAY "UPPER-CASE NATIONAL [" X "]"
    STOP RUN.
