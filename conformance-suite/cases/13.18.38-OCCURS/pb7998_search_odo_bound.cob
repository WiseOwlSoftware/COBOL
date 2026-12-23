*>--- conformance-case
*> id: pb7998_search_odo_bound
*> rules: [GR-13.18.38.4-7, 2002-GR-13.16.36.3-7, 2014-GR-13.18.38.3-7, GR-14.9.37.4-4, GR-14.9.37.4-9]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.38.4 GR7 (§2002:13.16.36.3 GR7, §2014:13.18.38.3 GR7): "At the time the subject of entry is referenced ... the value of the
*> data item referenced by data-name-1 shall fall within the bounds from integer-1 through integer-2. If the value ... does not
*> ..., the EC-BOUND-ODO exception condition is set to exist." SEARCH references the table. The count is 0 (below integer-1),
*> then 9 (above integer-2) with a WHEN phrase that names no element of the table. EC-BOUND-ODO is fatal, so neither AT END
*> nor the declarative of a SEARCH condition may stand in for it. The SORT and LENGTH legs are the control.
>>TURN EC-BOUND EC-RANGE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SRCHODO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C PIC 99 VALUE 5.
01 O.
   02 OE PIC 9 OCCURS 2 TO 6 TIMES DEPENDING ON C
      ASCENDING KEY IS OE INDEXED BY I.
01 F PIC 9 VALUE 0.
01 N PIC 99.
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND.
P1. DISPLAY "USE " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
M.
    MOVE "12345" TO O.
    MOVE 0 TO C.
    DISPLAY "CONTROL".
    COMPUTE N = FUNCTION LENGTH(O).
    SORT OE.
    DISPLAY "SEARCH 0".
    SET I TO 1.
    SEARCH OE AT END DISPLAY "BAD" WHEN OE(I) = 4 DISPLAY "BAD"
    END-SEARCH.
    DISPLAY "SEARCH ALL 0".
    SEARCH ALL OE AT END DISPLAY "BAD" WHEN OE(I) = 4 DISPLAY "BAD"
    END-SEARCH.
    MOVE 9 TO C.
    DISPLAY "SEARCH 9".
    SET I TO 1.
    SEARCH OE AT END DISPLAY "BAD" WHEN F = 1 DISPLAY "BAD"
    END-SEARCH.
    STOP RUN.
