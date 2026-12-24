*>--- conformance-case
*> id: pb7998_search_unallocated_based_table
*> rules: [GR-13.18.5.4-3, GR-14.9.37.4-4, GR-14.9.37.4-9, 2002-GR-14.8.34.3-4, 2014-GR-14.9.34.3-4]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.5.4 GR3: "If the subject of the entry or any item subordinate to it is referenced directly or indirectly while
*> its address is NULL, the EC-DATA-PTR-NULL exception condition is set to exist." SEARCH references its table, whatever its
*> index holds: E has no address, so the condition exists with the index inside the table, with the index past its end (where
*> an implementation that asks the index first takes AT END) and in SEARCH ALL. With an address the same SEARCH finds the element.
>>TURN EC-DATA CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7998BT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B BASED.
   02 E PIC 9 OCCURS 3 ASCENDING KEY E INDEXED BY IX.
01 W PIC X(3) VALUE "123".
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-ALL.
P1. DISPLAY "USE " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
M.
    DISPLAY "INSIDE". SET IX TO 1.
    SEARCH E AT END DISPLAY "BAD" WHEN E(IX) = 2 DISPLAY "BAD" END-SEARCH.
    DISPLAY "PAST THE END". SET IX TO 9.
    SEARCH E AT END DISPLAY "BAD" WHEN E(IX) = 2 DISPLAY "BAD" END-SEARCH.
    DISPLAY "ALL".
    SEARCH ALL E AT END DISPLAY "BAD" WHEN E(IX) = 2 DISPLAY "BAD" END-SEARCH.
    SET ADDRESS OF B TO ADDRESS OF W. SET IX TO 1.
    SEARCH E AT END DISPLAY "BAD" WHEN E(IX) = 2 DISPLAY "FOUND" END-SEARCH.
    STOP RUN.
