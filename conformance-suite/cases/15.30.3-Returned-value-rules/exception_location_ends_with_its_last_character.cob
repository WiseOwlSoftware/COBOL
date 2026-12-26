*>--- conformance-case
*> id: exception_location_ends_with_its_last_character
*> rules: [2002-RV-15.25.2-2, 2014-RV-15.27.2-2, RV-15.30.3-2, 2002-RV-15.26.2-2, 2014-RV-15.28.2-2,
*>    RV-15.31.3-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:15.30.3 RV2 b) and §2023:15.31.3 RV2 b) (§2014:15.27.2 RV2, §2014:15.28.2 RV2, §2002:15.25.2 RV2, §2002:15.26.2
*> RV2): with LOCATION in effect and an exception raised, the value is a character string that is "as long as is needed
*> to contain the location information". So its last character, at the position that FUNCTION LENGTH gives, is one of
*> the identification of the source line and no space. What identifies the line is the implementor's: it is not shown.
*> Fails if the value is filled with spaces to a fixed length, as those of EXCEPTION-STATUS and EXCEPTION-STATEMENT are.
>>TURN EC-USER CHECKING ON WITH LOCATION
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCENDS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L PIC 9(3).
01 LOC PIC X(200).
01 LOCN PIC N(200).
PROCEDURE DIVISION.
RAISE-P.
    RAISE EXCEPTION EC-USER-A
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION) TO L
    MOVE FUNCTION EXCEPTION-LOCATION TO LOC
    DISPLAY LOC (1:18)
    IF L > 18 AND LOC (L:1) NOT = SPACE
        DISPLAY "NO FILLER"
    ELSE
        DISPLAY "FILLER"
    END-IF
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION-N) TO L
    MOVE FUNCTION EXCEPTION-LOCATION-N TO LOCN
    IF L > 18 AND LOCN (L:1) NOT = N" "
        DISPLAY "NATIONAL, NO FILLER"
    ELSE
        DISPLAY "NATIONAL, FILLER"
    END-IF
    STOP RUN.
END PROGRAM LOCENDS.
