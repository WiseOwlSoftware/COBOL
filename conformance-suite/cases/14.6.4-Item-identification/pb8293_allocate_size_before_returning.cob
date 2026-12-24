*>--- conformance-case
*> id: pb8293_allocate_size_before_returning
*> rules: [GR-14.6.4-p2, 2014-GR-14.6.4-p2, 2002-GR-14.5.4-p2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> kb/Work PB8293. "the identifiers within a statement are evaluated in left
*> to right order as the first operation of the execution of that statement"
*> (2023:14.6.4 GR7, 2014:14.6.4, 2002:14.5.4), and ALLOCATE has no rule of
*> its own for the order: the number of characters, then the RETURNING item.
*>   ORDER   each function is activated where it is written.
*>   VALUE   the function in the subscript changes SIZE-N, whose value was
*>           taken before it.
*>   RANGE   both subscripts are out of range; the condition is the size's,
*>           so the statement ends before the second function is activated.
IDENTIFICATION DIVISION.
FUNCTION-ID. GIVES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SIZE-N PIC S9(4) EXTERNAL.
01 SHOWN.
   05 SHOWN-N PIC 9.
LINKAGE SECTION.
01 N PIC 9.
01 R PIC 9.
PROCEDURE DIVISION USING N RETURNING R.
P1.
    MOVE N TO SHOWN-N
    DISPLAY "  ACTIVATED " SHOWN
    MOVE N TO R
    MOVE -1 TO SIZE-N
    GOBACK.
END FUNCTION GIVES.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB8293A.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION GIVES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 POINTER-T TYPEDEF STRONG.
   05 PT USAGE POINTER OCCURS 3.
01 SIZE-N PIC S9(4) EXTERNAL.
01 OUTSIDE PIC 9 VALUE 9.
01 SIZES.
   05 SIZE-T PIC 9 OCCURS 3 VALUE 4.
01 POINTERS TYPE POINTER-T.
PROCEDURE DIVISION.
DECLARATIVES.
TAKES SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
TP.
    DISPLAY "  SUBSCRIPT"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
P1.
    SET PT(1) PT(2) PT(3) TO NULL
    DISPLAY "ORDER"
    ALLOCATE GIVES(1) CHARACTERS RETURNING PT(GIVES(2))
    IF PT(2) = NULL DISPLAY "  NULL" ELSE DISPLAY "  ADDRESS" END-IF
    DISPLAY "VALUE"
    MOVE 4 TO SIZE-N
    ALLOCATE SIZE-N CHARACTERS RETURNING PT(GIVES(3))
    IF PT(3) = NULL DISPLAY "  NULL" ELSE DISPLAY "  ADDRESS" END-IF.
>>TURN EC-BOUND-SUBSCRIPT CHECKING ON
P2.
    DISPLAY "RANGE"
    ALLOCATE SIZE-T(OUTSIDE) CHARACTERS RETURNING PT(GIVES(9))
    DISPLAY "END"
    STOP RUN.
END PROGRAM PB8293A.
