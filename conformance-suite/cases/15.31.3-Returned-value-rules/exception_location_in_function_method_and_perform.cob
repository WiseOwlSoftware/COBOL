*>--- conformance-case
*> id: exception_location_in_function_method_and_perform
*> rules: [RV-15.30.3-2, RV-15.31.3-2, RV-15.32.3-2, GR-14.9.28.4-14, FMT-14.9.28.2]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:15.30.3 RV2 and 15.31.3 RV2 name the runtime element by its
*> FUNCTION-ID, METHOD-ID or PROGRAM-ID paragraph, and apply when the
*> LOCATION option of the TURN directive or of the PERFORM statement
*> that enabled the checking is specified. The test
*> exception_location_and_statement_with_location shows programs and
*> the directive; this one shows a function, a method whose paragraph
*> is in a section, and a PERFORM with LOCATION, whose exception EC-
*> USER-P no directive names.
*> The location is the element, the procedure-name and an identifier of
*> the source line, which is the implementor's: the program tests for
*> its presence only. §2023:15.32.3 RV2: the statement is RAISE for
*> each.
*> Fails if a function or a method is not named, if its activator is
*> named, or if the LOCATION phrase of PERFORM has no effect.
>>TURN EC-USER-F EC-USER-M CHECKING ON WITH LOCATION
IDENTIFICATION DIVISION.
FUNCTION-ID. Loc-Fun.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X.
PROCEDURE DIVISION RETURNING R.
Fun-Para.
    RAISE EXCEPTION EC-USER-F
    MOVE "F" TO R
    GOBACK.
END FUNCTION Loc-Fun.
IDENTIFICATION DIVISION.
CLASS-ID. Loc-Cls.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. Loc-Meth.
PROCEDURE DIVISION.
Meth-Sect SECTION.
Meth-Para.
    RAISE EXCEPTION EC-USER-M.
END METHOD Loc-Meth.
END FACTORY.
END CLASS Loc-Cls.
IDENTIFICATION DIVISION.
PROGRAM-ID. Loc-Main.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION Loc-Fun
    CLASS Loc-Cls.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC X.
01 PART PIC 99.
01 LOC PIC X(80).
01 LOCN PIC X(80).
01 STM PIC X(63).
PROCEDURE DIVISION.
Start-Up.
    MOVE FUNCTION Loc-Fun TO F
    MOVE 19 TO PART
    PERFORM SHOW-IT
    INVOKE Loc-Cls "Loc-Meth"
    MOVE 34 TO PART
    PERFORM SHOW-IT
    SET LAST EXCEPTION TO OFF
    MOVE 20 TO PART
    PERFORM WITH LOCATION
        RAISE EXCEPTION EC-USER-P
      WHEN EC-USER-P
        PERFORM SHOW-IT
    END-PERFORM
    STOP RUN.
SHOW-IT.
    MOVE FUNCTION EXCEPTION-LOCATION TO LOC
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-LOCATION-N) TO LOCN
    MOVE FUNCTION EXCEPTION-STATEMENT TO STM
    DISPLAY "LOCATION   [" LOC (1:PART) "]"
    DISPLAY "LOCATION-N [" LOCN (1:PART) "]"
    IF FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION) > PART
            AND FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION-N) > PART
        DISPLAY "A LINE FOLLOWS"
    ELSE
        DISPLAY "NO LINE FOLLOWS"
    END-IF
    IF STM = "RAISE"
        DISPLAY "STATEMENT RAISE"
    ELSE
        DISPLAY "STATEMENT WRONG"
    END-IF.
END PROGRAM Loc-Main.
