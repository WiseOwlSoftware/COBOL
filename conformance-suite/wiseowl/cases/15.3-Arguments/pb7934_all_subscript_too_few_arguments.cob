*>--- conformance-case
*> id: pb7934_all_subscript_too_few_arguments
*> rules: [AR-15.3-p8]
*> accept: {from: 2023}
*> source-format: free
*>---
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
*> kb/Work PB7934 - WiseOwl COBOL's determination D-ALL-SUBSCRIPT-ARGUMENTS
*> (docs/conformance/3): a table (ALL) that is the whole argument list and
*> has one element in its range gives CONCAT, SUBSTITUTE and PRESENT-VALUE
*> no argument after argument-1. EC-ARGUMENT-FUNCTION is raised, the
*> reference has no value and the receiver keeps its content. TRIM's keyword
*> after a table of two elements follows an argument-2, the same condition.
*> The controls have the arguments the format requires.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7934F.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 3.
01 T.
   05 V PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
01 M PIC 9 VALUE 2.
01 U.
   05 A PIC 9 OCCURS 1 TO 3 TIMES DEPENDING ON M.
01 R PIC X(6).
01 P PIC 9.99.
PROCEDURE DIVISION.
DECLARATIVES.
FN SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
FN-1.
    DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-1.
    MOVE "a" TO V(1).
    MOVE "a" TO V(2).
    MOVE "k" TO V(3).
    MOVE FUNCTION CONCAT(V(ALL)) TO R.
    DISPLAY "CONCAT 3 " R.
    MOVE FUNCTION SUBSTITUTE(V(ALL)) TO R.
    DISPLAY "SUBSTITUTE 3 " R.
    MOVE 1 TO N.
    MOVE "keep" TO R.
    MOVE FUNCTION CONCAT(V(ALL)) TO R.
    DISPLAY "CONCAT 1 " R.
    MOVE FUNCTION SUBSTITUTE(V(ALL)) TO R.
    DISPLAY "SUBSTITUTE 1 " R.
    MOVE FUNCTION TRIM(V(ALL) LEADING "x") TO R.
    DISPLAY "TRIM 1 " R.
    MOVE 2 TO N.
    MOVE "keep" TO R.
    MOVE FUNCTION TRIM(V(ALL) LEADING) TO R.
    DISPLAY "TRIM 2 " R.
    MOVE 1 TO A(1).
    MOVE 2 TO A(2).
    COMPUTE P = FUNCTION PRESENT-VALUE(A(ALL)).
    DISPLAY "PRESENT-VALUE 2 " P.
    MOVE 1 TO M.
    MOVE 7 TO P.
    COMPUTE P = FUNCTION PRESENT-VALUE(A(ALL)).
    DISPLAY "PRESENT-VALUE 1 " P.
    STOP RUN.
