*>--- conformance-case
*> id: exit_perform_exception_checking_without_finally
*> rules: [GR-14.9.14.4-4]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.14.4 GR4: for an EXIT PERFORM in an exception-checking PERFORM statement, "control passes to an
*> implicit CONTINUE statement immediately preceding the END-PERFORM phrase specified for that PERFORM statement
*> or, if the FINALLY phrase is specified, immediately preceding the FINALLY phrase."
*> The first two statements have no FINALLY phrase: EXIT PERFORM stands in the statements that are checked, then
*> in a WHEN phrase. The third has one, which is executed after the EXIT PERFORM.
*> A compiler that treats EXIT PERFORM as CONTINUE there displays a line NOT REACHED; one that leaves the
*> statement at once in the third does not display FINALLY.
IDENTIFICATION DIVISION.
PROGRAM-ID. EPXNOF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ONE PIC 9 VALUE 1.
PROCEDURE DIVISION.
M-P.
    PERFORM
        DISPLAY "FIRST"
        IF ONE = 1
            EXIT PERFORM
        END-IF
        DISPLAY "NOT REACHED"
    WHEN EC-USER-EPX
        DISPLAY "NO EXCEPTION WAS RAISED"
    END-PERFORM
    DISPLAY "AFTER FIRST"
    PERFORM
        RAISE EXCEPTION EC-USER-EPX
    WHEN EC-USER-EPX
        DISPLAY "SECOND"
        IF ONE = 1
            EXIT PERFORM
        END-IF
        DISPLAY "NOT REACHED"
    END-PERFORM
    DISPLAY "AFTER SECOND"
    PERFORM
        DISPLAY "THIRD"
        IF ONE = 1
            EXIT PERFORM
        END-IF
        DISPLAY "NOT REACHED"
    WHEN EC-USER-EPX
        DISPLAY "NO EXCEPTION WAS RAISED"
    FINALLY
        DISPLAY "FINALLY"
    END-PERFORM
    DISPLAY "AFTER THIRD"
    STOP RUN.
