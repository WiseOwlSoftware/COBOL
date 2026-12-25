*>--- conformance-case
*> id: exception_location_that_is_not_saved
*> rules: [RV-15.30.3-1, RV-15.32.3-1, 2014-RV-15.27.2-1, 2002-RV-15.25.2-1]
*> accept: {from: 2002}
*> implementor-defined: [204]
*> requires: [A.3-46]
*> source-format: free
*>---
*> The TURN directive has no LOCATION phrase. If the implementor does not
*> save the location then (Annex A.1 item 204), EXCEPTION-LOCATION is "one
*> alphanumeric space" (§2002:15.25.2 RV1, §2014:15.27.2 RV1, §2023:15.30.3
*> RV1) and EXCEPTION-STATEMENT is spaces (§2023:15.32.3 RV1). If he saves
*> it, both have a text.
*> STRING overflows its receiver, so EC-OVERFLOW-STRING is the last
*> exception status.
*> Fails if the location has more than one space, or none, or if one of
*> the two functions has a text and the other has none.
>>TURN EC-OVERFLOW-STRING CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCNOTS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    STRING "ABCDEFG" DELIMITED BY SIZE INTO R
        ON OVERFLOW DISPLAY "OVERFLOW"
    END-STRING
    IF FUNCTION EXCEPTION-LOCATION = SPACE
        IF FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION) = 1
            DISPLAY "ONE SPACE"
        ELSE DISPLAY "LENGTH WRONG" END-IF
    ELSE DISPLAY "A LOCATION" END-IF
    IF FUNCTION EXCEPTION-STATEMENT = SPACES
        DISPLAY "NO STATEMENT"
    ELSE IF FUNCTION EXCEPTION-STATEMENT = "STRING"
        DISPLAY "STATEMENT STRING"
    ELSE DISPLAY "STATEMENT WRONG" END-IF END-IF
    STOP RUN.
