*>--- conformance-case
*> id: continue_after_negative_unchecked
*> rules: [GR-14.9.9.4-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.9.4 GR1: when arithmetic-expression-1 is less than zero, "a) The value of arithmetic-expression-1
*> is set to 0", and "c) If checking for FC-CONTINUE-LESS-THAN-ZERO is not enabled, processing continues with the
*> next executable statement."
*> No directive enables checking, so the USE procedure of the condition is not executed and there is no last
*> exception.
*> A compiler that sets the condition without the directive displays CONDITION, or does not display NO EXCEPTION.
IDENTIFICATION DIVISION.
PROGRAM-ID. CANEGU.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC S9 VALUE -3.
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-CONTINUE-LESS-THAN-ZERO.
D-P.
    DISPLAY "CONDITION".
END DECLARATIVES.
M SECTION.
M-P.
    DISPLAY "BEFORE"
    CONTINUE AFTER N SECONDS
    DISPLAY "NEXT STATEMENT"
    IF FUNCTION EXCEPTION-STATUS = SPACES
        DISPLAY "NO EXCEPTION"
    END-IF
    STOP RUN.
