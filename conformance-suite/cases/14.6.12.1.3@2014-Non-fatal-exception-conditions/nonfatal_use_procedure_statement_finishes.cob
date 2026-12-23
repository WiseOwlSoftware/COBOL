*>--- conformance-case
*> id: nonfatal_use_procedure_statement_finishes
*> rules: [2014-GR-14.6.12.1.3-2, 2002-GR-14.5.12.1.3-2]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> §2014:14.6.12.1.3 2) and §2002:14.5.12.1.3 2), word for word the same: "If execution of the declarative completes
*> normally, execution continues as specified in the statement for normal execution." The USE statement of neither edition
*> says anything else of a condition that is not an EC-I-O one, so the statement that activated the function or the method
*> finishes with the value returned, 1. COBOL-2023 sends control after the statement instead (§2023:14.9.49.4 GR13 a);
*> case nonfatal_use_procedure_ends_the_statement).
*>   1 COMPUTE stores 2                   2 STRING transfers 1Z
*>   3 IF runs THEN                       4 EVALUATE selects WHEN 1
*>   5 ADD gives 6                        6 MOVE of an inline method invocation stores 1
>>TURN EC-USER-A CHECKING ON
IDENTIFICATION DIVISION.
FUNCTION-ID. RAISER.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION RETURNING R RAISING EC-USER-A.
P.
    MOVE 1 TO R
    GOBACK RAISING EXCEPTION EC-USER-A.
END FUNCTION RAISER.
IDENTIFICATION DIVISION.
CLASS-ID. RAISECLS.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. ONE.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION RETURNING R RAISING EC-USER-A.
P.
    MOVE 1 TO R
    GOBACK RAISING EXCEPTION EC-USER-A.
END METHOD ONE.
END FACTORY.
END CLASS RAISECLS.
IDENTIFICATION DIVISION.
PROGRAM-ID. FINSTMT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION RAISER
    CLASS RAISECLS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 7.
01 M PIC 9 VALUE 7.
01 S PIC X(2) VALUE "--".
01 X PIC X.
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-A.
D-P.
    DISPLAY "D".
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    COMPUTE N = RAISER + 1
    MOVE N TO X
    DISPLAY "1 " X
    STRING RAISER "Z" DELIMITED BY SIZE INTO S END-STRING
    DISPLAY "2 " S
    IF RAISER = 1 DISPLAY "THEN" ELSE DISPLAY "ELSE" END-IF
    DISPLAY "3"
    EVALUATE RAISER WHEN 1 DISPLAY "ONE" WHEN OTHER DISPLAY "OTHER" END-EVALUATE
    DISPLAY "4"
    MOVE 5 TO N
    IF S NOT = SPACES
        ADD RAISER TO N
        MOVE N TO X
        DISPLAY "5 " X
    END-IF
    MOVE RAISECLS :: "ONE" TO M
    MOVE M TO X
    DISPLAY "6 " X
    STOP RUN.
END PROGRAM FINSTMT.
