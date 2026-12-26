*>--- conformance-case
*> id: comparison_functions_convert_to_national
*> rules: [2002-RV-15.40.3-1, 2002-RV-15.69.3-3, 2014-RV-15.47.3-1, 2014-RV-15.79.3-3, RV-15.51.4-1, RV-15.85.4-3]
*> accept: {from: 2002}
*> requires: [A.3-25, A.4.9]
*> source-format: free
*>---
*> §2023:15.85.4 RV3 and §2023:15.51.4 RV1 (§2014:15.79.3 RV3, §2014:15.47.3 RV1, §2002:15.69.3 RV3, §2002:15.40.3 RV1):
*> where one argument is national, "the other argument is converted to class national for purposes of comparison". The
*> national argument is so compared as it is: U+03A9, the capital omega.
*> STANDARD-COMPARE: in the default ordering table of ISO/IEC 14651 the Greek letters follow the Latin ones, so omega is
*> greater than z, whichever of the two comes first.
*> LOCALE-COMPARE: how omega and ? are ordered is the locale's, so only this is shown: the alphanumeric ? gives the
*> same as the national ?.
*> Fails if the national argument is converted to alphanumeric: omega becomes a substitution character such as ?, which
*> precedes z and is equal to the alphanumeric ?.
IDENTIFICATION DIVISION.
PROGRAM-ID. CMPTONAT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OMEGA, Z " FUNCTION STANDARD-COMPARE(NX"03A9" "z")
    DISPLAY "Z, OMEGA " FUNCTION STANDARD-COMPARE("z" NX"03A9")
    IF FUNCTION LOCALE-COMPARE(NX"03A9" "?" L1) = FUNCTION LOCALE-COMPARE(NX"03A9" N"?" L1)
        DISPLAY "NATIONAL FIRST SAME"
    ELSE
        DISPLAY "NATIONAL FIRST DIFFERS"
    END-IF
    IF FUNCTION LOCALE-COMPARE("?" NX"03A9" L1) = FUNCTION LOCALE-COMPARE(N"?" NX"03A9" L1)
        DISPLAY "NATIONAL SECOND SAME"
    ELSE
        DISPLAY "NATIONAL SECOND DIFFERS"
    END-IF
    STOP RUN.
END PROGRAM CMPTONAT.
