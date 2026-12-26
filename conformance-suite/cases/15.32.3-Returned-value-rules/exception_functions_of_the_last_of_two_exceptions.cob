*>--- conformance-case
*> id: exception_functions_of_the_last_of_two_exceptions
*> rules: [2002-RV-15.25.2-1, 2014-RV-15.27.2-1, RV-15.30.3-1,
*>    2002-RV-15.26.2-1, 2014-RV-15.28.2-1, RV-15.31.3-1,
*>    2002-RV-15.27.2-1, 2014-RV-15.29.2-1, RV-15.32.3-1]
*> accept: {from: 2002}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2002:15.25.2 RV1, 15.26.2 RV1 and 15.27.2 RV1 (§2014:15.27.2, 15.28.2
*> and 15.29.2, §2023:15.30.3, 15.31.3 and 15.32.3): "If the LOCATION
*> option of the TURN directive that enabled checking for the exception
*> condition associated with the last exception status is not specified and
*> the implementor does not save the location information", the value is
*> one space, one national space, or spaces only.
*> The overflow of the STRING statement in FIRST-P is checked WITH
*> LOCATION: the functions name STRING and FIRST-P. The size error of the
*> ADD statement in SECOND-P is checked without it, and it is the last
*> exception then. The functions give the spaces, or, where the implementor
*> saves the location, ADD and SECOND-P.
*> Fails if a function still gives the text of the first exception.
>>TURN EC-OVERFLOW-STRING CHECKING ON WITH LOCATION
>>TURN EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. EXCLAST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC X(3).
01 X PIC 9 VALUE 9.
01 LOC PIC X(80).
01 LOCN PIC N(80).
01 STM PIC X(63).
PROCEDURE DIVISION.
FIRST-P.
    STRING "ABCDEFG" DELIMITED BY SIZE INTO R
        ON OVERFLOW DISPLAY "OVERFLOW"
    END-STRING.
    PERFORM GET-IT.
    IF LOC (1:17) = "EXCLAST; FIRST-P;"
        DISPLAY "LOCATION OF THE FIRST"
    ELSE
        DISPLAY "LOCATION WRONG"
    END-IF.
    IF LOCN (1:17) = N"EXCLAST; FIRST-P;"
        DISPLAY "LOCATION-N OF THE FIRST"
    ELSE
        DISPLAY "LOCATION-N WRONG"
    END-IF.
    IF STM = "STRING"
        DISPLAY "STATEMENT OF THE FIRST"
    ELSE
        DISPLAY "STATEMENT WRONG"
    END-IF.
SECOND-P.
    ADD 1 TO X
        ON SIZE ERROR DISPLAY "SIZE ERROR"
    END-ADD.
    PERFORM GET-IT.
    IF LOC = SPACES OR LOC (1:18) = "EXCLAST; SECOND-P;"
        DISPLAY "LOCATION OF THE LAST"
    ELSE
        DISPLAY "LOCATION WRONG"
    END-IF.
    IF LOCN = SPACES OR LOCN (1:18) = N"EXCLAST; SECOND-P;"
        DISPLAY "LOCATION-N OF THE LAST"
    ELSE
        DISPLAY "LOCATION-N WRONG"
    END-IF.
    IF STM = SPACES OR STM = "ADD"
        DISPLAY "STATEMENT OF THE LAST"
    ELSE
        DISPLAY "STATEMENT WRONG"
    END-IF.
    STOP RUN.
GET-IT.
    MOVE FUNCTION EXCEPTION-LOCATION TO LOC.
    MOVE FUNCTION EXCEPTION-LOCATION-N TO LOCN.
    MOVE FUNCTION EXCEPTION-STATEMENT TO STM.
