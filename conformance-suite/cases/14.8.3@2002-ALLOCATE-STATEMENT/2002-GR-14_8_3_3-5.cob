*>--- conformance-case
*> id: 2002-GR-14_8_3_3-5
*> rules: [2002-GR-14.8.3.3-5, 2014-GR-14.9.3.3-5, GR-14.9.3.4-5]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.3.3 GR5: "If the specified amount of storage is not available for allocation". §2002:14.8.3.3 GR5a: "if
*> the RETURNING phrase is specified, the data item referenced by data-name-2 is set to the predefined address NULL".
*> §2002:14.8.3.3 GR5c: "the EC-STORAGE-NOT-AVAIL exception condition is set to exist". Whether 999999999999999999
*> characters are available is a fact of the machine, so the program checks that NULL and the exception condition come
*> together or not at all. The pointer had an address before, which no outcome leaves in it.
*> A compiler that leaves the pointer as it was displays POINTER UNCHANGED. One that returns NULL without the exception
*> condition, or raises it and returns an address, displays INCONSISTENT. On a machine that supplies the storage the
*> failure itself is not shown.
*> The later texts have the same rule: §2014:14.9.3.3 GR5, §2023:14.9.3.4 GR5.
>>TURN EC-STORAGE-NOT-AVAIL CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. ALLOCNA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X VALUE "A".
01 P USAGE POINTER.
01 E PIC X(30).
PROCEDURE DIVISION.
MAIN-P.
    SET P TO ADDRESS OF W
    SET LAST EXCEPTION TO OFF
    ALLOCATE 999999999999999999 CHARACTERS RETURNING P
    MOVE FUNCTION EXCEPTION-STATUS TO E
    IF P = ADDRESS OF W
        DISPLAY "POINTER UNCHANGED"
    ELSE
        DISPLAY "POINTER SET"
    END-IF
    IF (P = NULL AND E = "EC-STORAGE-NOT-AVAIL") OR (P NOT = NULL AND E = SPACES)
        DISPLAY "CONSISTENT"
    ELSE
        DISPLAY "INCONSISTENT " E
    END-IF
    STOP RUN.
