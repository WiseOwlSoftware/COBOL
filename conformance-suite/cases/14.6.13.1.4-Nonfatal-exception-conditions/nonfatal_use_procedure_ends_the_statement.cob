*>--- conformance-case
*> id: nonfatal_use_procedure_ends_the_statement
*> rules: [GR-14.9.49.4-13, GR-14.6.13.1.4-3, GR-8.5.1.9.6-1, GR-14.9.49.4-2]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.4, A.4.12]
*> source-format: free
*>---
*> §2023:14.6.13.1.4 3): the declarative runs and "If execution of the declarative completes normally, execution
*> continues as specified in the rules for normal execution." §2023:14.9.49.4 GR13 a) is that rule: "If the exception
*> condition is not fatal, control is returned to an implicit CONTINUE statement following the statement whose
*> execution caused the exception." The condition a function or an inline method invocation propagates is one of the
*> statement that holds the reference (§2023:14.9.33.4 GR2 a) 2.), so after each D that statement has done nothing more:
*>   1 COMPUTE stores nothing (7)         2 STRING transfers nothing (--)
*>   3 IF runs neither branch             4 EVALUATE selects no WHEN phrase
*>   5 ADD inside an IF: the ADD alone is left, the IF goes on (5)
*>   6 MOVE of an inline method invocation stores nothing (7)
*>   7 §2023:8.5.1.9.6 GR1: the implicit change past the expected capacity 3 "shall be allowed to continue" when the
*>     procedure "executes a RESUME statement with the NEXT STATEMENT phrase"; a procedure that completes normally
*>     leaves the capacity at 2. A MOVE of zero elements more: capacity 2.
*>   8 the same with RESUME AT NEXT STATEMENT: the capacity is 5 and the element holds the value.
>>TURN EC-USER-A EC-BOUND-OVERFLOW CHECKING ON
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
PROGRAM-ID. ENDSTMT.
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
01 RSM PIC 9 VALUE 0.
01 TBL.
    05 E PIC 9 OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 3.
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-A.
D-P.
    DISPLAY "D".
O-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-OVERFLOW.
O-P.
    DISPLAY "O"
    IF RSM = 1 RESUME AT NEXT STATEMENT END-IF.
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
    MOVE 9 TO E (5)
    IF CAP = 2 DISPLAY "7 TWO" ELSE DISPLAY "7 OTHER" END-IF
    MOVE 1 TO RSM
    MOVE 9 TO E (5)
    MOVE E (5) TO X
    IF CAP = 5 DISPLAY "8 FIVE " X ELSE DISPLAY "8 OTHER" END-IF
    STOP RUN.
END PROGRAM ENDSTMT.
