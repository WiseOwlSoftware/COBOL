*>--- conformance-case
*> id: module_name_stack_that_does_not_fit
*> rules: [RV-15.65.4-2]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:15.65.4 RV2: "If the information to be returned does not fit
*> into the temporary returned item, then as much information as fits
*> is placed in the temporary returned item and the nonfatal EC-BOUND-
*> FUNC-RET-VALUE exception condition is set to exist." The length of
*> the item is the implementor's, so the program asks for a relation
*> that holds for each.
*> A program whose name has 30 characters activates itself to a depth
*> of 200. The list that STACK gives in the last activation (RV9) has
*> an entry for each of the 200, one for the main program and one for
*> the operating environment, so 201 semicolons part them. The list is
*> whole and no condition is set, or it is shorter and the condition
*> is.
*> Fails if the list is cut and the condition is not set, or if the
*> condition is set for a whole list.
>>TURN EC-BOUND-FUNC-RET-VALUE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. STKMAIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9(3) VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    CALL "STKDEEP-A-NAME-OF-THIRTY-CHARS" USING N
    DISPLAY "END"
    STOP RUN.
END PROGRAM STKMAIN.
IDENTIFICATION DIVISION.
PROGRAM-ID. STKDEEP-A-NAME-OF-THIRTY-CHARS IS RECURSIVE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V PIC X(9000).
01 SEMIS PIC 9(4).
01 EXS PIC X(31).
LINKAGE SECTION.
01 N PIC 9(3).
PROCEDURE DIVISION USING N.
MAIN-P.
    ADD 1 TO N
    IF N < 200
        CALL "STKDEEP-A-NAME-OF-THIRTY-CHARS" USING N
        GOBACK
    END-IF
    SET LAST EXCEPTION TO OFF
    MOVE FUNCTION MODULE-NAME(STACK) TO V
    MOVE FUNCTION EXCEPTION-STATUS TO EXS
    MOVE 0 TO SEMIS
    INSPECT V TALLYING SEMIS FOR ALL ";"
    EVALUATE TRUE
        WHEN EXS = "EC-BOUND-FUNC-RET-VALUE" AND SEMIS < 201
            DISPLAY "LIST CUT AND CONDITION SET, OR LIST WHOLE"
        WHEN EXS = SPACES AND SEMIS = 201
            DISPLAY "LIST CUT AND CONDITION SET, OR LIST WHOLE"
        WHEN OTHER
            DISPLAY "WRONG"
    END-EVALUATE
    GOBACK.
END PROGRAM STKDEEP-A-NAME-OF-THIRTY-CHARS.
