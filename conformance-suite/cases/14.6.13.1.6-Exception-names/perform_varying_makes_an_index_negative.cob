*>--- conformance-case
*> id: perform_varying_makes_an_index_negative
*> rules: [2002-GR-14.5.12.1.5-T14.73, 2014-GR-14.6.12.1.5-T14.84,
*>    GR-14.6.13.1.6-T13.109]
*> accept: {from: 2002}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2002:14.5.12.1.5, table 14: EC-RANGE-INDEX, "Index made negative or too large for container". From 2014 the
*> description is "Index set outside the range of values allowed by the implementor". The companion with a large index is
*> suite14_perform_varying_index_range.
*> Each repetition of the PERFORM adds BIG, a negative number of eighteen digits, to the index of a table of three
*> elements. The declarative prints the name and the fatal condition ends the run unit.
*> Fails if the index is made negative and the loop goes on: NOT RAISED.
>>TURN EC-RANGE-INDEX CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PVMIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC X OCCURS 3 TIMES INDEXED BY IX.
01 BIG PIC S9(18) VALUE -999999999999999999.
01 N PIC 99 VALUE 0.
01 ST PIC X(31).
PROCEDURE DIVISION.
DECLARATIVES.
D-SEC SECTION.
    USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
D-P.
    MOVE FUNCTION EXCEPTION-STATUS TO ST
    DISPLAY ST.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    PERFORM VARYING IX FROM 1 BY BIG UNTIL N > 40
        ADD 1 TO N
    END-PERFORM
    DISPLAY "NOT RAISED"
    STOP RUN.
END PROGRAM PVMIN.
