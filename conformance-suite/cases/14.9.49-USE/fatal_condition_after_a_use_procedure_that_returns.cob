*>--- conformance-case
*> id: fatal_condition_after_a_use_procedure_that_returns
*> rules: [GR-14.9.49.4-13]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:14.9.49.4 GR13 b): after the USE procedure for a condition that does
*> not begin with EC-I-O, "If the exception condition is fatal, execution
*> continues as specified in 14.6.12, Abnormal run unit termination."
*> EC-BOUND-SUBSCRIPT is fatal in the table of exception-names
*> (§2023:14.6.13.1.5). The procedure displays its line and returns, and the
*> run unit ends: the line AFTER is not displayed. A compiler that returns to
*> the statement after the MOVE, as for a condition that is not fatal, displays
*> it.
>>TURN EC-BOUND-SUBSCRIPT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. FATUSE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TBL.
   05 ELEM PIC X OCCURS 3 TIMES VALUE "A".
01 N PIC 9 VALUE 4.
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
D-P.
    DISPLAY "USE PROCEDURE".
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    DISPLAY "BEFORE"
    MOVE "B" TO ELEM (N)
    DISPLAY "AFTER"
    STOP RUN.
