*>--- conformance-case
*> id: exception_location_in_a_function_and_a_method
*> rules: [2002-RV-15.25.2-2, 2002-RV-15.26.2-2, 2014-RV-15.27.2-2,
*>    2014-RV-15.28.2-2]
*> accept: [2002, 2014]
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2002:15.25.2 RV2 and §2002:15.26.2 RV2 (§2014:15.27.2 RV2,
*> §2014:15.28.2 RV2), the TURN directive with LOCATION: the first part is
*> the name of the runtime element "as specified in the FUNCTION-ID,
*> METHOD-ID, or PROGRAM-ID paragraph of the function, method, or program
*> containing the statement". exception_location_names_as_written shows
*> programs; here RAISE statements stand in a function and in a method,
*> whose paragraph is in a section.
*> The line identifier that ends the text is the implementor's, so the
*> program tests for its presence only. DISPLAY-OF takes a national
*> argument alone.
*> Fails if a function or a method is not named, or if the program that
*> activates it is named.
>>TURN EC-USER-F EC-USER-M CHECKING ON WITH LOCATION
IDENTIFICATION DIVISION.
FUNCTION-ID. Whr-Fun.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X.
PROCEDURE DIVISION RETURNING R.
Fun-Para.
    RAISE EXCEPTION EC-USER-F
    MOVE "F" TO R
    GOBACK.
END FUNCTION Whr-Fun.
IDENTIFICATION DIVISION.
CLASS-ID. Whr-Cls.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. Whr-Meth.
PROCEDURE DIVISION.
Meth-Sect SECTION.
Meth-Para.
    RAISE EXCEPTION EC-USER-M.
END METHOD Whr-Meth.
END FACTORY.
END CLASS Whr-Cls.
IDENTIFICATION DIVISION.
PROGRAM-ID. Whr-Main.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION Whr-Fun
    CLASS Whr-Cls.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC X.
01 PART PIC 99.
01 LOC PIC X(80).
01 LOCN PIC X(80).
PROCEDURE DIVISION.
Start-Up.
    MOVE FUNCTION Whr-Fun TO F
    MOVE 19 TO PART
    PERFORM SHOW-IT
    INVOKE Whr-Cls "Whr-Meth"
    MOVE 34 TO PART
    PERFORM SHOW-IT
    STOP RUN.
SHOW-IT.
    MOVE FUNCTION EXCEPTION-LOCATION TO LOC
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-LOCATION-N) TO LOCN
    DISPLAY "LOCATION   [" LOC (1:PART) "]"
    DISPLAY "LOCATION-N [" LOCN (1:PART) "]"
    IF FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION) > PART
            AND FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION-N) > PART
        DISPLAY "A LINE FOLLOWS"
    ELSE
        DISPLAY "NO LINE FOLLOWS"
    END-IF.
END PROGRAM Whr-Main.
