*>--- conformance-case
*> id: invalid_key_condition_not_enabled
*> rules: [GR-9.1.14-1]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:9.1.14: the I-O status "is set to a value indicating the invalid key condition", "and, if enabled, the
*> EC-I-O-INVALID-KEY exception condition is set to exist."
*> Checking for the condition is not enabled at the start of a program, so the first READ of an absent record sets the
*> status, 23, and the INVALID KEY phrase is executed, but the condition does not exist: the last exception status
*> still indicates no exception, for which EXCEPTION-STATUS returns spaces (§2023:15.33.3). The TURN directive enables
*> the checking, and the same READ then sets the condition to exist. The last READ stands after a directive that
*> disables the checking and after SET LAST EXCEPTION TO OFF, so the name of the READ before does not stay.
*> Fails if the condition is set although its checking is not enabled, or never.
IDENTIFICATION DIVISION.
PROGRAM-ID. INVKOFF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "invkoff.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
        RELATIVE KEY IS RK FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 RK PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE 1 TO RK
    MOVE "ONE" TO F-REC
    WRITE F-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    CLOSE F
    OPEN INPUT F
    MOVE 9 TO RK
    READ F
        INVALID KEY DISPLAY "NOT ENABLED " ST " [" FUNCTION EXCEPTION-STATUS "]"
    END-READ
    >>TURN EC-I-O-INVALID-KEY CHECKING ON
    READ F
        INVALID KEY DISPLAY "ENABLED     " ST " [" FUNCTION EXCEPTION-STATUS "]"
    END-READ
    >>TURN EC-I-O-INVALID-KEY CHECKING OFF
    SET LAST EXCEPTION TO OFF
    READ F
        INVALID KEY DISPLAY "OFF AGAIN   " ST " [" FUNCTION EXCEPTION-STATUS "]"
    END-READ
    CLOSE F
    STOP RUN.
