*>--- conformance-case
*> id: invoke_any_length_parameter_typed_and_universal
*> rules: [2014-GR-14.9.22.3-7, 2002-GR-14.8.22.3-7, GR-14.9.23.4-7]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2014:14.9.22.3 GR7 c) (§2002:14.8.22.3 GR7 c), §2023:14.9.23.4 GR7 c)): "If identifier-1 is a universal object
*> reference and the method being invoked is a COBOL method, neither a formal parameter nor the returning item in the
*> invoked method shall be described with the ANY LENGTH clause". The condition has two sides, with one method, one
*> argument and checking on in the program and in the method:
*>  TYPED      identifier-1 is described with the class-name: no violation. The method runs, its parameter has the
*>             length of the argument, 6, and its MOVE reaches the argument.
*>  UNIVERSAL  identifier-1 is a universal object reference: EC-OO-UNIVERSAL is raised and the method does not run, so
*>             the argument keeps its value. The declarative resumes at the next statement.
*> The argument has the ANY LENGTH clause as the parameter has, so a method is found by its signature too
*> (§2014:9.3.6, match rule 3 e)).
*> Fails if the condition is raised for every parameter with the clause, or for none.
>>TURN EC-OO CHECKING ON
IDENTIFICATION DIVISION.
CLASS-ID. IALCLS INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. TAKE.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X ANY LENGTH.
PROCEDURE DIVISION USING L.
MAIN-PARA.
    IF FUNCTION LENGTH(L) = 6
        DISPLAY "TAKE OF 6: " L
    ELSE
        DISPLAY "TAKE OF ANOTHER LENGTH: " L
    END-IF
    MOVE "UVWXYZ" TO L.
END METHOD TAKE.
END OBJECT.
END CLASS IALCLS.
IDENTIFICATION DIVISION.
PROGRAM-ID. IALMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS IALCLS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(6) VALUE "ABCDEF".
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "IALSUB" USING W
    DISPLAY "END " W
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. IALSUB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T USAGE OBJECT REFERENCE IALCLS.
01 U USAGE OBJECT REFERENCE.
LINKAGE SECTION.
01 A PIC X ANY LENGTH.
PROCEDURE DIVISION USING A.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-OO.
H-P.
    IF FUNCTION EXCEPTION-STATUS = "EC-OO-UNIVERSAL"
        DISPLAY "EC-OO-UNIVERSAL"
    ELSE
        DISPLAY "OTHER CONDITION"
    END-IF
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    INVOKE IALCLS "NEW" RETURNING T
    SET U TO T
    DISPLAY "TYPED"
    INVOKE T "TAKE" USING A
    DISPLAY "A IS " A
    MOVE "GHIJKL" TO A
    DISPLAY "UNIVERSAL"
    INVOKE U "TAKE" USING A
    DISPLAY "A IS " A
    GOBACK.
END PROGRAM IALSUB.
END PROGRAM IALMAIN.
