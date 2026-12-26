*>--- conformance-case
*> id: each_based_item_is_null_in_the_initial_state
*> rules: [2002-GR-14.5.2.1.2.1-L2.4, 2014-GR-14.6.2.1.2.1-L2.4, GR-14.6.2.3.2-L2.5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.6.2.3.2, item 5 (item 4 in §2002:14.5.2.1.2.1 and §2014:14.6.2.1.2.1): "The address of each based item
*> is set to null", when the data is placed in its initial state. EACHBAS has two based items and gives both an
*> address. In the second activation, with the data in the last-used state, both have it still; the CANCEL
*> statement makes the third activation one with the initial state again, and both are null. A compiler that resets
*> the first or the last based item alone shows the other one SET after the CANCEL.
IDENTIFICATION DIVISION.
PROGRAM-ID. EACHBASM.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "FIRST"
    CALL "EACHBAS"
    DISPLAY "SECOND"
    CALL "EACHBAS"
    CANCEL "EACHBAS"
    DISPLAY "CANCELLED"
    CALL "EACHBAS"
    STOP RUN.
END PROGRAM EACHBASM.
IDENTIFICATION DIVISION.
PROGRAM-ID. EACHBAS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(4) VALUE "WWWW".
01 B1 PIC X(4) BASED.
01 B2 PIC X(4) BASED.
PROCEDURE DIVISION.
SUB-P.
    IF ADDRESS OF B1 = NULL
        DISPLAY "  B1 NULL"
    ELSE
        DISPLAY "  B1 SET"
    END-IF
    IF ADDRESS OF B2 = NULL
        DISPLAY "  B2 NULL"
    ELSE
        DISPLAY "  B2 SET"
    END-IF
    SET ADDRESS OF B1 TO ADDRESS OF W
    SET ADDRESS OF B2 TO ADDRESS OF W
    GOBACK.
END PROGRAM EACHBAS.
